import { Injectable, HttpException, HttpStatus, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import Stripe from 'stripe';
import { In, Repository } from 'typeorm';
import { PaymentGateway } from './entities/payment-gateway.entity';
import { OrderDetails } from '../order/entities/orderDetails.entity';
import { Products } from '../products/entities/product.entity';
import { User } from '../users/entities/user.entity';
import { ConfigService } from '@nestjs/config';
import { CartLine, cartTotal, normalizeLines } from '../order/pricing';

export const PAYMENT_CURRENCY = 'pkr';

@Injectable()
export class PaymentGatewayService {
  private stripe: Stripe;

  constructor(
    @InjectRepository(PaymentGateway)
    private paymentRepository: Repository<PaymentGateway>,

    @InjectRepository(OrderDetails)
    private orderRepository: Repository<OrderDetails>,

    @InjectRepository(User)
    private userRepository: Repository<User>,

    @InjectRepository(Products)
    private productRepository: Repository<Products>,

    private configService: ConfigService,
  ) {
    // CHANGED: fail fast instead of hanging ~80s, and don't retry silently
    this.stripe = new Stripe(this.configService.get<string>('STRIPE_SECRET_KEY')?.trim(), {
      apiVersion: '2025-08-27.basil',
      timeout: 15000,
      maxNetworkRetries: 0,
    });
  }

  async getAllPayments(): Promise<PaymentGateway[]> {
    try {
      return await this.paymentRepository.find({
        relations: ['user', 'order'],
        order: { id: 'DESC' },
      });
    } catch (err: any) {
      console.error('❌ Error fetching payments:', err.message);
      throw new HttpException('Failed to fetch payments', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  /**
   * Creates a PKR PaymentIntent. The amount is calculated here from the
   * database (never trusted from the client).
   */
  async createPaymentIntent(userId: number, items: CartLine[]) {
    console.log('➡️ createPaymentIntent start, userId =', userId); // ADDED
    if (!userId) throw new BadRequestException('userId is required');
    const lines = normalizeLines(items);

    const user = await this.userRepository.findOneBy({ id: userId });
    if (!user) throw new HttpException('User not found', HttpStatus.NOT_FOUND);
    console.log('✔ user found'); // ADDED

    const products = await this.productRepository.findBy({
      id: In(lines.map((l) => l.productId)),
    });
    if (products.length !== lines.length) {
      throw new BadRequestException('One or more products not found');
    }
    for (const l of lines) {
      const p = products.find((x) => x.id === l.productId)!;
      if (p.stock < l.quantity) {
        throw new BadRequestException(`Insufficient stock for ${p.title}`);
      }
    }
    console.log('✔ products checked, calling Stripe...'); // ADDED

    const total = cartTotal(products, lines);

    try {
      const intent = await this.stripe.paymentIntents.create({
        amount: Math.round(total * 100), // PKR minor units (paisa)
        currency: PAYMENT_CURRENCY,
        automatic_payment_methods: { enabled: true },
        metadata: { userId: String(userId) },
      });
      console.log('✔ Stripe intent created', intent.id); // ADDED

      const payment = this.paymentRepository.create({
        user,
        paymentMethod: 'Stripe',
        transactionId: intent.id,
        amount: total,
        status: 'PENDING',
      });
      await this.paymentRepository.save(payment);
      console.log('✔ payment saved'); // ADDED

      return {
        clientSecret: intent.client_secret,
        paymentIntentId: intent.id,
        amount: total,
        currency: 'PKR',
      };
    } catch (err: any) {
      console.error('❌ Stripe error:', err.type, err.code, err.message); // CHANGED: more detail
      throw new HttpException(
        err.message || 'Stripe payment creation failed',
        HttpStatus.BAD_REQUEST,
      );
    }
  }

  /**
   * Asks Stripe whether the payment really succeeded. Throws if it did not,
   * if the amount/currency/user do not match, or if it was already used.
   */
  async assertPaidIntent(
    intentId: string,
    userId: number,
    expectedTotal: number,
  ): Promise<PaymentGateway> {
    let intent: Stripe.PaymentIntent;
    try {
      intent = await this.stripe.paymentIntents.retrieve(intentId);
    } catch (err: any) {
      // CHANGED: log the real reason instead of swallowing it
      console.error('❌ Stripe retrieve error:', err.type, err.code, err.message);
      throw new BadRequestException('Payment could not be found');
    }

    if (intent.status !== 'succeeded') {
      throw new BadRequestException(`Payment not completed (${intent.status})`);
    }
    if (intent.currency !== PAYMENT_CURRENCY) {
      throw new BadRequestException('Payment currency mismatch');
    }
    if (intent.amount_received !== Math.round(expectedTotal * 100)) {
      throw new BadRequestException('Payment amount does not match the order total');
    }
    if (intent.metadata?.userId !== String(userId)) {
      throw new BadRequestException('Payment belongs to a different user');
    }

    const payment = await this.paymentRepository.findOne({
      where: { transactionId: intentId },
      relations: ['order'],
    });
    if (!payment) throw new BadRequestException('Unknown payment');
    if (payment.order) {
      throw new BadRequestException('This payment was already used for an order');
    }
    return payment;
  }

  /**
   * Refunds a payment that was taken but did not end in an order.
   * Never throws. Returns true if the refund went through.
   */
  async refundSafely(payment: PaymentGateway): Promise<boolean> {
    try {
      await this.stripe.refunds.create({ payment_intent: payment.transactionId });
      payment.status = 'REFUNDED';
      await this.paymentRepository.save(payment);
      console.log('↩️ Refunded payment', payment.transactionId);
      return true;
    } catch (err: any) {
      console.error('⚠️ Refund failed for', payment.transactionId, err.message);
      return false;
    }
  }

  /** Refunds the payment linked to an order (used when an order is cancelled). */
  async refundForOrder(orderId: number): Promise<boolean> {
    const payment = await this.paymentRepository.findOne({
      where: { order: { id: orderId } },
      relations: ['order'],
    });
    if (!payment || payment.status !== 'SUCCESS') return false;
    return this.refundSafely(payment);
  }

  constructWebhook(rawBody: Buffer, signature: string) {
    return this.stripe.webhooks.constructEvent(
      rawBody,
      signature,
      this.configService.get<string>('STRIPE_WEBHOOK_SECRET'),
    );
  }

  /** Webhook only updates the payment record. Orders are created by POST /order. */
  async handleWebhook(event: Stripe.Event) {
    if (
      event.type === 'payment_intent.succeeded' ||
      event.type === 'payment_intent.payment_failed'
    ) {
      const intent = event.data.object as Stripe.PaymentIntent;
      const payment = await this.paymentRepository.findOne({
        where: { transactionId: intent.id },
      });
      if (!payment || payment.status === 'REFUNDED') return;
      payment.status = event.type === 'payment_intent.succeeded' ? 'SUCCESS' : 'FAILED';
      await this.paymentRepository.save(payment);
    }
  }
}