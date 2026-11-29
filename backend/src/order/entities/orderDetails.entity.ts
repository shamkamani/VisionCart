import { Products } from '../../products/entities/product.entity';
import { User } from '../../users/entities/user.entity';
import { PaymentGateway } from '../../payment-gateway/entities/payment-gateway.entity';
import { OrderItem } from './order-item.entity';
import { OrderStatusHistory } from './order-status-history.entity';
import {
  Column,
  CreateDateColumn,
  Entity,
  PrimaryGeneratedColumn,
  ManyToOne,
  JoinColumn,
  ManyToMany,
  JoinTable,
  OneToMany,
  OneToOne,
} from 'typeorm';

const num = { to: (v: number) => v, from: (v: string | number) => Number(v) };

export const ORDER_STATUSES = [
  'pending',
  'processing',
  'shipped',
  'delivered',
  'cancelled',
] as const;

@Entity()
export class OrderDetails {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  firstName: string;

  @Column()
  lastName: string;

  @Column()
  email: string;

  @Column()
  mobileNo: string;

  @Column()
  address: string;

  @Column()
  city: string;

  @Column()
  state: string;

  /** 'Stripe' (online) or 'COD' */
  @Column()
  paymentType: string;

  /** pending | processing | shipped | delivered | cancelled */
  @Column({ default: 'pending' })
  status: string;

  /** unpaid | paid | refunded */
  @Column({ default: 'unpaid' })
  paymentStatus: string;

  @Column('decimal', { precision: 12, scale: 2, default: 0, transformer: num })
  total: number;

  @CreateDateColumn({ type: 'datetime', precision: 6 })
  createdAt: Date;

  @ManyToOne(() => User, (user) => user.orderDetails)
  @JoinColumn({ name: 'userId' })
  user: User;

  // PaymentGateway owns this relation (it has the orderId JoinColumn).
  @OneToOne(() => PaymentGateway, (payment) => payment.order)
  payment: PaymentGateway;

  @ManyToMany(() => Products, (product) => product.orderDetails, { cascade: true })
  @JoinTable({ name: 'OrderedProducts' })
  products: Products[];

  @OneToMany(() => OrderItem, (item) => item.order, { cascade: true })
  items: OrderItem[];

  @OneToMany(() => OrderStatusHistory, (h) => h.order)
  statusHistory: OrderStatusHistory[];
}
