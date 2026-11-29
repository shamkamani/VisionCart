import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, In, Repository } from 'typeorm';
import { UpdateOrderDto } from './dto/update-order.dto';
import { Products } from '../products/entities/product.entity';
import { OrderDetailsDto } from './dto/create-order.dto';
import { ORDER_STATUSES, OrderDetails } from './entities/orderDetails.entity';
import { OrderItem } from './entities/order-item.entity';
import { OrderStatusHistory } from './entities/order-status-history.entity';
import { PaymentGateway } from '../payment-gateway/entities/payment-gateway.entity';
import { PaymentGatewayService } from '../payment-gateway/payment-gateway.service';
import { EmailService } from '../auth/email.service';
import { cartTotal, normalizeLines, unitPriceOf } from './pricing';

const FLOW = ['pending', 'processing', 'shipped', 'delivered'];
const LABELS: Record<string, string> = {
  pending: 'Order placed',
  processing: 'Processing',
  shipped: 'Shipped',
  delivered: 'Delivered',
  cancelled: 'Cancelled',
};

@Injectable()
export class OrderService {
  constructor(
    @InjectRepository(OrderDetails)
    private readonly orderRepository: Repository<OrderDetails>,
    @InjectRepository(Products)
    private readonly productRepository: Repository<Products>,
    private readonly dataSource: DataSource,
    private readonly emailService: EmailService,
    private readonly paymentService: PaymentGatewayService,
    private readonly configService: ConfigService,
  ) {}

  private isOnline(paymentType: string): boolean {
    const t = String(paymentType ?? '').toLowerCase();
    return t.includes('stripe') || t.includes('card') || t.includes('online');
  }

  private clean(order: OrderDetails): OrderDetails {
    if (order?.user) delete (order.user as any).password;
    return order;
  }

  // ── Place order ────────────────────────────────────────────────────────────
  async placeOrder(dto: OrderDetailsDto) {
    if (!dto.userId) throw new BadRequestException('userId is required');
    for (const f of ['firstName', 'lastName', 'email', 'mobileNo', 'address', 'city']) {
      if (!String((dto as any)[f] ?? '').trim()) {
        throw new BadRequestException(`${f} is required`);
      }
    }

    const lines = normalizeLines(dto.products);
    const ids = lines.map((l) => l.productId);
    const online = this.isOnline(dto.paymentType);

    // 1) Price the cart on the server
    const preview = await this.productRepository.findBy({ id: In(ids) });
    if (preview.length !== lines.length) {
      throw new NotFoundException('One or more products not found');
    }
    const expectedTotal = cartTotal(preview, lines);

    // 2) Online payments must be confirmed by Stripe BEFORE any order exists
    let payment: PaymentGateway | null = null;
    if (online) {
      if (!dto.paymentIntentId) {
        throw new BadRequestException(
          'Online payment must be completed before placing the order',
        );
      }
      payment = await this.paymentService.assertPaidIntent(
        dto.paymentIntentId,
        dto.userId,
        expectedTotal,
      );
    }

    // 3) Create the order, deduct stock and link the payment atomically
    let savedId: number;
    try {
      savedId = await this.dataSource.transaction(async (manager) => {
        const products = await manager.find(Products, {
          where: { id: In(ids) },
          lock: { mode: 'pessimistic_write' },
        });
        if (products.length !== lines.length) {
          throw new NotFoundException('One or more products not found');
        }
        for (const l of lines) {
          const p = products.find((x) => x.id === l.productId)!;
          if (p.stock < l.quantity) {
            throw new BadRequestException(`Insufficient stock for ${p.title}`);
          }
        }
        const total = cartTotal(products, lines);
        if (total !== expectedTotal) {
          throw new BadRequestException('Prices changed. Please review your cart.');
        }

        for (const l of lines) {
          const p = products.find((x) => x.id === l.productId)!;
          p.stock -= l.quantity;
        }
        await manager.save(Products, products);

        const items = lines.map((l) => {
          const p = products.find((x) => x.id === l.productId)!;
          return manager.create(OrderItem, {
            productId: p.id,
            title: p.title,
            quantity: l.quantity,
            unitPrice: unitPriceOf(p),
          });
        });

        const order = manager.create(OrderDetails, {
          firstName: dto.firstName.trim(),
          lastName: dto.lastName.trim(),
          email: dto.email.trim(),
          mobileNo: dto.mobileNo.trim(),
          address: dto.address.trim(),
          city: dto.city.trim(),
          state: dto.state || '',
          paymentType: online ? 'Stripe' : 'COD',
          status: 'pending',
          paymentStatus: online ? 'paid' : 'unpaid',
          total,
          products,
          items,
          user: { id: dto.userId } as any,
        });
        const saved = await manager.save(OrderDetails, order);

        await manager.save(
          OrderStatusHistory,
          manager.create(OrderStatusHistory, {
            order: saved,
            status: 'pending',
            note: online
              ? 'Order placed. Online payment received.'
              : 'Order placed. Cash on delivery.',
          }),
        );

        if (payment) {
          payment.order = saved;
          payment.status = 'SUCCESS';
          await manager.save(PaymentGateway, payment);
        }
        return saved.id;
      });
    } catch (e) {
      // Money was taken but no order was created: give it back.
      if (payment) await this.paymentService.refundSafely(payment);
      throw e;
    }

    const order = await this.findOne(savedId);

    // Email in the background so the app is not kept waiting
    void this.emailService
      .sendOrderConfirmation(order.email, {
        id: order.id,
        items: order.items.map((i) => ({
          name: i.title,
          quantity: i.quantity,
          price: i.unitPrice,
        })),
        total: order.total,
        paymentMethod: order.paymentType,
        paymentStatus: order.paymentStatus,
      })
      .catch(() => undefined);

    return { message: 'Order placed successfully', order };
  }

  // ── Reads ──────────────────────────────────────────────────────────────────
  async findAll(): Promise<OrderDetails[]> {
    const orders = await this.orderRepository.find({
      relations: ['user', 'products', 'items'],
      order: { id: 'DESC' },
    });
    return orders.map((o) => this.clean(o));
  }

  async findByUser(userId: number): Promise<OrderDetails[]> {
    return this.orderRepository.find({
      where: { user: { id: userId } },
      relations: ['items'],
      order: { id: 'DESC' },
    });
  }

  async findOne(id: number): Promise<OrderDetails> {
    const order = await this.orderRepository.findOne({
      where: { id },
      relations: ['user', 'products', 'items', 'statusHistory'],
      order: { statusHistory: { createdAt: 'ASC' } },
    });
    if (!order) throw new NotFoundException(`Order with ID ${id} not found`);
    return this.clean(order);
  }

  /** Data for the tracking screen: current status plus a step timeline. */
  async tracking(id: number) {
    const order = await this.findOne(id);
    const history = order.statusHistory ?? [];
    const at = (s: string) => history.find((h) => h.status === s)?.createdAt ?? null;

    let steps: { status: string; label: string; done: boolean; at: Date | null }[];
    if (order.status === 'cancelled') {
      const reached = FLOW.filter((s) => at(s));
      steps = [...reached, 'cancelled'].map((s) => ({
        status: s,
        label: LABELS[s],
        done: true,
        at: at(s),
      }));
    } else {
      const current = FLOW.indexOf(order.status);
      steps = FLOW.map((s, i) => ({
        status: s,
        label: LABELS[s],
        done: i <= current,
        at: at(s),
      }));
    }

    return {
      id: order.id,
      status: order.status,
      paymentType: order.paymentType,
      paymentStatus: order.paymentStatus,
      total: order.total,
      createdAt: order.createdAt,
      steps,
      history: history.map((h) => ({
        status: h.status,
        label: LABELS[h.status] ?? h.status,
        note: h.note,
        at: h.createdAt,
      })),
    };
  }

  // ── Status changes ─────────────────────────────────────────────────────────
  async updateStatus(id: number, status: string, note?: string): Promise<OrderDetails> {
    const next = String(status ?? '').toLowerCase();
    if (!(ORDER_STATUSES as readonly string[]).includes(next)) {
      throw new BadRequestException(`Status must be one of: ${ORDER_STATUSES.join(', ')}`);
    }

    let refundNeeded = false;
    await this.dataSource.transaction(async (manager) => {
      const order = await manager.findOne(OrderDetails, {
        where: { id },
        relations: ['items'],
      });
      if (!order) throw new NotFoundException(`Order with ID ${id} not found`);
      if (order.status === next) return;
      if (order.status === 'delivered' || order.status === 'cancelled') {
        throw new BadRequestException(`A ${order.status} order cannot be changed`);
      }

      if (next === 'cancelled') {
        for (const item of order.items) {
          await manager.increment(Products, { id: item.productId }, 'stock', item.quantity);
        }
        refundNeeded = order.paymentStatus === 'paid';
      }

      order.status = next;
      await manager.save(OrderDetails, order);
      await manager.save(
        OrderStatusHistory,
        manager.create(OrderStatusHistory, { order, status: next, note: note ?? null }),
      );
    });

    if (refundNeeded) {
      const refunded = await this.paymentService.refundForOrder(id);
      await this.orderRepository.update(id, {
        paymentStatus: refunded ? 'refunded' : 'paid',
      });
    }
    return this.findOne(id);
  }

  /** A customer may cancel only their own order, and only while it is pending. */
  async cancelByUser(id: number, userId: number): Promise<OrderDetails> {
    const order = await this.orderRepository.findOne({
      where: { id },
      relations: ['user'],
    });
    if (!order) throw new NotFoundException(`Order with ID ${id} not found`);
    if (!userId || order.user?.id !== Number(userId)) {
      throw new ForbiddenException('This is not your order');
    }
    if (order.status !== 'pending') {
      throw new BadRequestException('Only pending orders can be cancelled');
    }
    return this.updateStatus(id, 'cancelled', 'Cancelled by customer');
  }

  // ── Other edits ────────────────────────────────────────────────────────────
  /** Only contact/address fields can be edited here. Status has its own route. */
  async update(id: number, dto: UpdateOrderDto): Promise<OrderDetails> {
    await this.findOne(id);
    const allowed = ['firstName', 'lastName', 'email', 'mobileNo', 'address', 'city', 'state'];
    const patch: Record<string, any> = {};
    for (const k of allowed) {
      if ((dto as any)[k] !== undefined) patch[k] = (dto as any)[k];
    }
    if (Object.keys(patch).length > 0) await this.orderRepository.update(id, patch);
    return this.findOne(id);
  }

  async remove(id: number): Promise<void> {
    const order = await this.findOne(id);
    await this.orderRepository.remove(order);
  }
}