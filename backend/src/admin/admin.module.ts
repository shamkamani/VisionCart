import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { AdminGuard } from './guards/admin.guard';
import { OrderDetails } from '../order/entities/orderDetails.entity';
import { User } from '../users/entities/user.entity';
import { Products } from '../products/entities/product.entity';
import { Category } from '../category/entities/category.entity';
import { Review } from '../reviews/entities/review.entity';
import { Admin } from './entities/admin_entity';
import { OrderModule } from '../order/order.module';

// JwtModule is registered globally in app.module.ts (same secret for signing
// and verifying), so it is intentionally NOT registered here.
// OrderModule exports OrderService, so admin status changes share the same
// history / restock / refund logic as customer actions.
@Module({
  imports: [
    TypeOrmModule.forFeature([User, Products, OrderDetails, Category, Review, Admin]),
    OrderModule,
  ],
  controllers: [AdminController],
  providers: [AdminService, AdminGuard],
  exports: [AdminService],
})
export class AdminModule {}