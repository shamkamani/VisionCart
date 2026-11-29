import { Module } from '@nestjs/common';
import { OrderService } from './order.service';
import { OrderController } from './order.controller';
import { TypeOrmModule } from '@nestjs/typeorm';
import { OrderDetails } from './entities/orderDetails.entity';
import { OrderItem } from './entities/order-item.entity';
import { OrderStatusHistory } from './entities/order-status-history.entity';
import { User } from '../users/entities/user.entity';
import { Products } from '../products/entities/product.entity';
import { PaymentGateway } from '../payment-gateway/entities/payment-gateway.entity';
import { PaymentGatewayModule } from '../payment-gateway/payment-gateway.module';
import { EmailService } from '../auth/email.service';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      OrderDetails,
      OrderItem,
      OrderStatusHistory,
      User,
      Products,
      PaymentGateway,
    ]),
    PaymentGatewayModule,
  ],
  controllers: [OrderController],
  providers: [OrderService, EmailService],
  exports: [OrderService],
})
export class OrderModule {}
