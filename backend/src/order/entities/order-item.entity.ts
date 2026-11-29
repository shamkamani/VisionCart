import { Column, Entity, JoinColumn, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { OrderDetails } from './orderDetails.entity';

const num = { to: (v: number) => v, from: (v: string | number) => Number(v) };

@Entity('order_item')
export class OrderItem {
  @PrimaryGeneratedColumn()
  id: number;

  @ManyToOne(() => OrderDetails, (o) => o.items, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'orderId' })
  order: OrderDetails;

  @Column()
  productId: number;

  /** Title at the time of purchase (kept even if the product changes later). */
  @Column()
  title: string;

  @Column()
  quantity: number;

  @Column('decimal', { precision: 12, scale: 2, transformer: num })
  unitPrice: number;
}
