import { Module } from '@nestjs/common';
import { ReviewsService } from './reviews.service';
import { ReviewsController } from './reviews.controller';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Review } from './entities/review.entity';
import { Products } from '../products/entities/product.entity';  // FIX: was 'src/...'
import { User } from '../users/entities/user.entity';            // FIX: was 'src/...'

@Module({
  imports: [TypeOrmModule.forFeature([Review, Products, User])],
  controllers: [ReviewsController],
  providers: [ReviewsService],
})
export class ReviewsModule {}
