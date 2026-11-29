import { Products } from '../../products/entities/product.entity';
import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  OneToMany,
} from 'typeorm';

@Entity()
export class Category {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  name: string;

  @Column({ type: 'longblob',nullable:true })
  image: Buffer;

  @OneToMany(() => Products, (product) => product.category)
  products: Products[];
}
