import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateReviewDto } from './dto/create-review.dto';
import { InjectRepository } from '@nestjs/typeorm';
import { Review } from './entities/review.entity';
import { Repository } from 'typeorm';
import { Products } from '../products/entities/product.entity';  // FIX: was 'src/...'
import { User } from '../users/entities/user.entity';            // FIX: was 'src/...'

@Injectable()
export class ReviewsService {
  constructor(
    @InjectRepository(Review) private reviewRepo: Repository<Review>,
    @InjectRepository(Products) private productRepo: Repository<Products>,
    @InjectRepository(User) private userRepo: Repository<User>,
  ) {}

  async create(dto: CreateReviewDto): Promise<Review> {
    const user = await this.userRepo.findOneBy({ id: dto.userId });
    if (!user) throw new NotFoundException('User not found');

    const product = await this.productRepo.findOneBy({ id: dto.productId });
    if (!product) throw new NotFoundException('Product not found');

    const review = this.reviewRepo.create({
      rating: dto.rating,
      comment: dto.comment,
      product: { id: dto.productId },
      user: { id: dto.userId },
    });

    return this.reviewRepo.save(review);
  }

  async findByProduct(productId: number): Promise<Review[]> {
    return this.reviewRepo.find({
      where: { product: { id: productId } },
      relations: ['user'],
      order: { createdAt: 'DESC' },
    });
  }

  async findByUser(userId: number): Promise<Review[]> {
    return this.reviewRepo.find({
      where: { user: { id: userId } },
      relations: ['product'],
      order: { createdAt: 'DESC' },
    });
  }
}
