import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ArSession } from './entities/ar-session.entity';
import { ArSessionService } from './ar-session.service';
import { ArSessionController } from './ar-session.controller';

@Module({
  imports: [TypeOrmModule.forFeature([ArSession])],
  controllers: [ArSessionController],
  providers: [ArSessionService],
  exports: [ArSessionService],
})
export class ArSessionModule {}

export { ArSession };
