import { Module } from '@nestjs/common';
import { AuthService } from './auth.service';
import { AuthController } from './auth.controller';
import { UsersModule } from '../users/users.module';   // FIX: was 'src/...' absolute import
import { EmailService } from './email.service';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Otp } from './entities/otp.entity';
import { AdminModule } from 'src/admin/admin.module';

// FIX: removed duplicate JwtModule.register() — already registered globally in app.module.ts

@Module({
  imports: [
    AdminModule,
    UsersModule,
    TypeOrmModule.forFeature([Otp]),
  ],
  controllers: [AuthController],
  providers: [AuthService, EmailService],
})
export class AuthModule {}
