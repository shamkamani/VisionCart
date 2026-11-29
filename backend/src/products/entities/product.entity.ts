import {
  Column,
  Entity,
  PrimaryGeneratedColumn,
  ManyToOne,
  JoinColumn,
  ManyToMany,
  OneToMany,
  CreateDateColumn,
} from 'typeorm';
import { Category } from '../../category/entities/category.entity';
import { OrderDetails } from '../../order/entities/orderDetails.entity';
import { Review } from '../../reviews/entities/review.entity';
import { Wishlist } from '../../wishlist/entities/wishlist.entity';
import { ArSession } from '../../ar-session/entities/ar-session.entity';

@Entity()
export class Products {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  title: string;

  @Column()
  description: string;

  @Column()
  price: number;

  @CreateDateColumn({ nullable: true })
  createdAt: Date;

  @Column()
  stock: number;

  @Column({ type: 'longblob', nullable: true })   // FIX: nullable so product can be created without image
  image: Buffer;

  @Column({ nullable: true })
  modelPath: string;

  @Column({ default: 0 })                          // FIX: was non-nullable with no default — caused INSERT crash
  discount: number;

  @Column({ default: 0 })                          // FIX: same
  discountPrice: number;

  @Column({ default: true })
  isActive: boolean;

  @Column({ nullable: true })
  fileName: string;

  @ManyToOne(() => Category)
  @JoinColumn({ name: 'categoryId' })
  category: Category;

  @ManyToMany(() => OrderDetails, (orderDetails) => orderDetails.products)
  orderDetails: OrderDetails[];

  @OneToMany(() => Review, (review) => review.product)
  reviews: Review[];

  @OneToMany(() => Wishlist, (wishlist) => wishlist.product)
  wishlist: Wishlist[];

  @OneToMany(() => ArSession, (session) => session.product)
  arSessions: ArSession[];
}
