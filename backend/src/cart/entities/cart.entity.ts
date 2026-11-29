import { Products } from '../../products/entities/product.entity';
import { User } from '../../users/entities/user.entity';
import { Column, Entity, PrimaryGeneratedColumn, ManyToOne, JoinColumn } from 'typeorm';

@Entity()
export class Cart {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  quantity: number;

  @ManyToOne(() => User, (user) => user.wishlist)
  @JoinColumn({ name: 'userId' })
  user: User;

  @ManyToOne(() => Products, (product) => product.wishlist)
  @JoinColumn({ name: 'productId' })
  product: Products;

  @Column()
  totalPrice: number;

  @Column()
  totalOrderPrice: number;
}