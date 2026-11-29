import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { JwtModule } from '@nestjs/jwt';
import { ConfigModule } from '@nestjs/config';
import { HttpModule } from '@nestjs/axios';
import { PassportModule } from '@nestjs/passport';

import { jwtConstants } from './auth/contants';
import mailConfig from './config/mail.config';

import { UsersModule } from './users/users.module';
import { AuthModule } from './auth/auth.module';
import { ProductsModule } from './products/products.module';
import { CategoryModule } from './category/category.module';
import { CartModule } from './cart/cart.module';
import { OrderModule } from './order/order.module';
import { ReviewsModule } from './reviews/reviews.module';
import { PaymentGatewayModule } from './payment-gateway/payment-gateway.module';
import { WishlistModule } from './wishlist/wishlist.module';
import { ArSessionModule } from './ar-session/ar-session.module';
import { AdminModule } from './admin/admin.module';
import { AiRecommendationsModule } from './ai-recommendations/ai-recommendations.module';
import { AppController } from './app.controller';
import { AppService } from './app.service';

@Module({
  imports: [
    TypeOrmModule.forRoot({
      type: 'mysql',
      host: process.env.DB_HOST || 'localhost',
      port: parseInt(process.env.DB_PORT || '3306'),
      username: process.env.DB_USERNAME || 'root',
      password: process.env.DB_PASSWORD || '',
      database: process.env.DB_NAME || 'homefit',
      synchronize: false,
      autoLoadEntities: true,
      keepConnectionAlive: true,
      extra: {
        connectionLimit: 10,
        waitForConnections: true,
        connectTimeout: 60000,
      },
    }),
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
      load: [mailConfig],
    }),
    HttpModule,
    PassportModule,
    JwtModule.register({
      global: true,
      secret: jwtConstants.secret,
      signOptions: { expiresIn: '1d' },
    }),
    UsersModule,
    AuthModule,
    ProductsModule,
    CategoryModule,
    CartModule,
    OrderModule,
    ReviewsModule,
    PaymentGatewayModule,
    WishlistModule,
    ArSessionModule,
    AdminModule,
    AiRecommendationsModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}