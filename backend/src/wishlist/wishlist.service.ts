import {
  Injectable,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Wishlist } from './entities/wishlist.entity';

@Injectable()
export class WishlistService {
  constructor(
    @InjectRepository(Wishlist)
    private readonly wishlistRepo: Repository<Wishlist>,
  ) {}

  async add(userId: number, productId: number) {
    const existing = await this.wishlistRepo.findOne({
      where: {
        user: { id: userId },
        product: { id: productId },
      },
    });

    if (existing) {
      throw new ConflictException('Product already in wishlist');
    }

    const item = this.wishlistRepo.create({
      user: { id: userId } as any,
      product: { id: productId } as any,
    });

    return this.wishlistRepo.save(item);
  }

  async getByUser(userId: number) {
    return this.wishlistRepo.find({
      where: { user: { id: userId } },
      relations: ['product', 'product.category'],
      order: { addedAt: 'DESC' },
    });
  }

  async remove(userId: number, productId: number) {
    const item = await this.wishlistRepo.findOne({
      where: {
        user: { id: userId },
        product: { id: productId },
      },
    });

    if (!item) {
      throw new NotFoundException('Wishlist item not found');
    }

    await this.wishlistRepo.remove(item);

    return { message: 'Removed from wishlist' };
  }

  async isWishlisted(userId: number, productId: number): Promise<boolean> {
    const item = await this.wishlistRepo.findOne({
      where: {
        user: { id: userId },
        product: { id: productId },
      },
    });

    return !!item;
  }
}