import { OrderDetails } from '../../order/entities/orderDetails.entity';
import { Review } from '../../reviews/entities/review.entity';
import { Cart } from '../../cart/entities/cart.entity';
import { Wishlist } from '../../wishlist/entities/wishlist.entity';
import { ArSession } from '../../ar-session/entities/ar-session.entity';
import { PaymentGateway } from '../../payment-gateway/entities/payment-gateway.entity';
import { Column, Entity, PrimaryGeneratedColumn, OneToMany } from 'typeorm';

@Entity()
export class User {
  @PrimaryGeneratedColumn()
  id: number;

  @Column({ nullable: true })
  profilePic: string;

  @Column()
  firstName: string;

  @Column()
  lastName: string;

  @Column({ select: false })
  password: string;

  @Column({ unique: true })
  email: string;

  @Column({ nullable: true })
  phone: string;

  @Column({ default: 'active' })
  status: string;

  // false until the user confirms the OTP sent to their email at signup
  @Column({ default: false })
  isVerified: boolean;

  @OneToMany(() => OrderDetails, (orderDetails) => orderDetails.user)
  orderDetails: OrderDetails[];

  @OneToMany(() => PaymentGateway, (paymentGateway) => paymentGateway.user)
  payments: PaymentGateway[];

  @OneToMany(() => Review, (review) => review.user)
  reviews: Review[];

  @OneToMany(() => Wishlist, (wishlist) => wishlist.user)
  wishlist: Wishlist[];

  @OneToMany(() => ArSession, (session) => session.user)
  arSessions: ArSession[];
}