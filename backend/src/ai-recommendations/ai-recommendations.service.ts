import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, MoreThan } from 'typeorm';
import { Products } from '../products/entities/product.entity';
import { OrderDetails } from '../order/entities/orderDetails.entity';
import { Wishlist } from '../wishlist/entities/wishlist.entity';

// Rule codes reported by the service:
//   R1     categories taken from the user's orders
//   R2     categories taken from the user's wishlist
//   R3     already ordered or wishlisted products are excluded
//   TOPUP  fewer matches than the limit, so newest in-stock items of any
//          category were added
//   R4     new-user fallback: newest in-stock items
type RecommendationResult = { rules: string[]; products: Products[] };

@Injectable()
export class AiRecommendationsService {
  constructor(
    @InjectRepository(Products)
    private productRepo: Repository<Products>,

    @InjectRepository(OrderDetails)
    private orderRepo: Repository<OrderDetails>,

    @InjectRepository(Wishlist)
    private wishlistRepo: Repository<Wishlist>,
  ) {}

  // Same return shape as before, so existing callers are not affected.
  async getRecommendations(userId: number, limit = 10): Promise<Products[]> {
    return (await this.compute(userId, limit)).products;
  }

  // Which rules were applied for this user (F10, F12).
  async getRules(userId: number, limit = 10): Promise<{ rules: string[] }> {
    return { rules: (await this.compute(userId, limit)).rules };
  }

  private async compute(
    userId: number,
    limit: number,
  ): Promise<RecommendationResult> {
    // Step 1: Orders
    const orders = await this.orderRepo.find({
      where: { user: { id: userId } },
      relations: ['products', 'products.category'],
    });

    const orderCategoryIds = new Set<number>();
    const wishlistCategoryIds = new Set<number>();
    const excludeProductIds = new Set<number>();

    orders.forEach(order => {
      (order.products ?? []).forEach(product => {
        excludeProductIds.add(product.id);
        if (product.category) orderCategoryIds.add(product.category.id);
      });
    });

    // Step 2: Wishlist (rows without a product are skipped, F14)
    const wishlist = await this.wishlistRepo.find({
      where: { user: { id: userId } },
      relations: ['product', 'product.category'],
    });

    wishlist.forEach(item => {
      if (!item.product) return;
      excludeProductIds.add(item.product.id);
      if (item.product.category) {
        wishlistCategoryIds.add(item.product.category.id);
      }
    });

    const categoryIds = new Set<number>([
      ...orderCategoryIds,
      ...wishlistCategoryIds,
    ]);

    // Step 3: Category-based recommendations
    if (categoryIds.size > 0) {
      const rules: string[] = [];
      if (orderCategoryIds.size > 0) rules.push('R1');
      if (wishlistCategoryIds.size > 0) rules.push('R2');
      if (excludeProductIds.size > 0) rules.push('R3');

      const recommended = await this.productRepo
        .createQueryBuilder('p')
        .leftJoinAndSelect('p.category', 'c')
        .where('c.id IN (:...categoryIds)', {
          categoryIds: Array.from(categoryIds),
        })
        .andWhere(
          excludeProductIds.size > 0
            ? 'p.id NOT IN (:...excludeIds)'
            : '1=1',
          excludeProductIds.size > 0
            ? { excludeIds: Array.from(excludeProductIds) }
            : {},
        )
        .andWhere('p.stock > 0')
        .orderBy('p.createdAt', 'DESC')
        .take(limit)
        .getMany();

      if (recommended.length >= limit) return { rules, products: recommended };

      // Step 4: Top-up
      const existingIds = recommended.map(p => p.id);

      const topUp = await this.productRepo
        .createQueryBuilder('p')
        .leftJoinAndSelect('p.category', 'c')
        .where('p.id NOT IN (:...ids)', {
          ids: [...existingIds, ...Array.from(excludeProductIds), 0],
        })
        .andWhere('p.stock > 0')
        .orderBy('p.createdAt', 'DESC')
        .take(limit - recommended.length)
        .getMany();

      if (topUp.length > 0) rules.push('TOPUP');
      return { rules, products: [...recommended, ...topUp] };
    }

    // Step 5: New user fallback
    const products = await this.productRepo.find({
      where: { stock: MoreThan(0) },
      relations: ['category'],
      order: { createdAt: 'DESC' },
      take: limit,
    });
    return { rules: ['R4'], products };
  }

  async getUserPreferences(userId: number) {
    const orders = await this.orderRepo.find({
      where: { user: { id: userId } },
      relations: ['products', 'products.category'],
    });

    const map = new Map<string, number>();

    orders.forEach(order => {
      (order.products ?? []).forEach(product => {
        if (product.category) {
          const name = product.category.name;
          map.set(name, (map.get(name) ?? 0) + 1);
        }
      });
    });

    return Array.from(map.entries())
      .sort((a, b) => b[1] - a[1])
      .map(([category, count]) => ({ category, count }));
  }
}