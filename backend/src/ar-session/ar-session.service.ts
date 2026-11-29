import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ArSession } from './entities/ar-session.entity';
import { CreateArSessionDto } from './dto/create-ar-session.dto';

@Injectable()
export class ArSessionService {
  constructor(
    @InjectRepository(ArSession)
    private arSessionRepo: Repository<ArSession>,
  ) {}

  async log(dto: CreateArSessionDto) {
    const session = this.arSessionRepo.create({
      user: dto.userId ? ({ id: dto.userId } as any) : undefined,
      product: { id: dto.productId } as any,
      durationSeconds: dto.durationSeconds ?? 0,
      action: dto.action ?? 'viewed',
    });

    return this.arSessionRepo.save(session);
  }

  async getTopArProducts(limit = 10) {
    return this.arSessionRepo
      .createQueryBuilder('s')
      .select('s.productId', 'productId')
      .addSelect('COUNT(s.id)', 'sessionCount')
      .groupBy('s.productId')
      .orderBy('sessionCount', 'DESC')
      .limit(limit)
      .getRawMany();
  }

  async getSessionCount(): Promise<number> {
    return this.arSessionRepo.count();
  }
}