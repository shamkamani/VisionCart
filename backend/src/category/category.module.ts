import { Module } from '@nestjs/common';
import { CategoryController } from './category.controller';
import { CategoryService } from './category.service';
import { TypeOrmModule } from '@nestjs/typeorm/dist/typeorm.module';
import { Category } from './entities/category.entity';
import { MulterModule } from '@nestjs/platform-express/multer';
import { memoryStorage } from 'multer';


@Module({
  imports: [TypeOrmModule.forFeature([Category]), MulterModule.register({ storage: memoryStorage() })],
  controllers: [CategoryController],
  providers: [CategoryService],
})
export class CategoryModule {}
