import { Injectable, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { Like, Repository } from 'typeorm';
import { Products } from './entities/product.entity';
import { Category } from '../category/entities/category.entity';
import { CreateProductDto } from './dto/create-product.dto';
import { UpdateProductDto } from './dto/update-product.dto';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class ProductsService {
  constructor(
    @InjectRepository(Products)
    private productRepository: Repository<Products>,
    @InjectRepository(Category)
    private categoryRepository: Repository<Category>,
    private configService: ConfigService,
  ) {}

  private get baseUrl(): string {
    return this.configService.get<string>('BASE_URL', 'http://localhost:3000');
  }

  async create(
    createProductDto: CreateProductDto,
    files: { image?: Express.Multer.File[]; model?: Express.Multer.File[] },
  ): Promise<Products> {
    console.log('DTO received:', JSON.stringify(createProductDto));
    console.log('Files received:', files?.image?.length, files?.model?.length);
    const category = await this.categoryRepository.findOneBy({
      id: Number(createProductDto.categoryId), // ✅ multipart sends strings, cast to number
    });
    if (!category) throw new NotFoundException('Category not found');

    let image: Buffer | null = null;
    let modelPath: string | null = null;

    if (files?.image && files.image.length > 0) {
      image = files.image[0].buffer;
    }

    if (files?.model && files.model.length > 0) {
      const modelFile = files.model[0];
      const uploadDir = path.join(process.cwd(), 'uploads', 'models');
      if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });
      const savedFileName = `${Date.now()}-${modelFile.originalname}`;
      fs.writeFileSync(path.join(uploadDir, savedFileName), modelFile.buffer);
      modelPath = savedFileName;
    }

    // ✅ Explicitly cast all numeric fields — multipart/form-data sends everything as strings.
    // Spreading the DTO directly would save "0" for price/stock/discount (TypeORM coerces to 0).
    const newProduct = this.productRepository.create({
      title:         createProductDto.title,
      description:   createProductDto.description,
      price:         Number(createProductDto.price),
      stock:         Number(createProductDto.stock),
      discount:      Number(createProductDto.discount ?? 0),
      discountPrice: Number(createProductDto.discountPrice ?? 0),
      category,
      image,
      modelPath,
    });

    return this.productRepository.save(newProduct);
  }

  async findAll() {
    const products = await this.productRepository.find({
      relations: ['category'],
    });

    return products.map((product) => ({
      id:            product.id,
      title:         product.title,
      description:   product.description,
      price:         product.price,
      stock:         product.stock,
      discount:      product.discount,
      discountPrice: product.discountPrice,
      createdAt:     product.createdAt,
      category:      product.category,
      isActive:      product.isActive,
      image: product.image
        ? `data:image/jpeg;base64,${Buffer.from(product.image).toString('base64')}`
        : null,
      modelPath: product.modelPath,
      fileType:  product.modelPath ? '3d' : 'image',
      modelUrl:  product.modelPath
        ? `${this.baseUrl}/uploads/models/${product.modelPath}`
        : null,
    }));
  }

  async findOne(id: number): Promise<any> {
    const product = await this.productRepository.findOne({
      where: { id },
      relations: ['category'],
    });
    if (!product) throw new NotFoundException(`Product #${id} not found`);

    // ✅ Use 'image' key (not 'imageUrl') — matches ProductModel.fromJson(j['image'])
    return {
      id:            product.id,
      title:         product.title,
      description:   product.description,
      price:         product.price,
      stock:         product.stock,
      discount:      product.discount,
      discountPrice: product.discountPrice,
      createdAt:     product.createdAt,
      category:      product.category,
      isActive:      product.isActive,
      modelPath:     product.modelPath,
      fileType:      product.modelPath ? '3d' : 'image',
      image: product.image
        ? `data:image/jpeg;base64,${Buffer.from(product.image).toString('base64')}`
        : null,
      modelUrl: product.modelPath
        ? `${this.baseUrl}/uploads/models/${product.modelPath}`
        : null,
    };
  }

  async findByCategory(categoryId: number) {
    return this.productRepository.find({
      where: { category: { id: categoryId } },
      relations: ['category'],
    });
  }

  async update(id: number, updateProductDto: UpdateProductDto, imageBuffer?: Buffer) {
    const product = await this.productRepository.findOne({
      where: { id },
      relations: ['category'],
    });
    if (!product) throw new NotFoundException('Product not found');

    if (updateProductDto.categoryId) {
      const category = await this.categoryRepository.findOneBy({
        id: Number(updateProductDto.categoryId), // ✅ cast here too
      });
      if (!category) throw new NotFoundException('Category not found');
      product.category = category;
    }

    // ✅ Cast numeric fields on update as well
    if (updateProductDto.price !== undefined)         product.price         = Number(updateProductDto.price);
    if (updateProductDto.stock !== undefined)         product.stock         = Number(updateProductDto.stock);
    if (updateProductDto.discount !== undefined)      product.discount      = Number(updateProductDto.discount);
    if (updateProductDto.discountPrice !== undefined) product.discountPrice = Number(updateProductDto.discountPrice);
    if (updateProductDto.title !== undefined)         product.title         = updateProductDto.title;
    if (updateProductDto.description !== undefined)   product.description   = updateProductDto.description;
    if (updateProductDto.isActive !== undefined)      product.isActive      = updateProductDto.isActive;

    if (imageBuffer) product.image = imageBuffer;

    return this.productRepository.save(product);
  }

  async remove(id: number): Promise<void> {
    const product = await this.productRepository.findOne({ where: { id } });
    if (!product) throw new NotFoundException(`Product #${id} not found`);
    await this.productRepository.remove(product);
  }

  async searchProducts(search = '', page = 1, limit = 10) {
    const skip = (page - 1) * limit;
    const [products, total] = await this.productRepository.findAndCount({
      where: [{ title: Like(`%${search}%`) }],
      relations: ['category'],
      skip,
      take: limit,
    });

    return {
      totalItems:  total,
      totalPages:  Math.ceil(total / limit),
      currentPage: page,
      products: products.map((p) => ({
        ...p,
        image: p.image
          ? `data:image/jpeg;base64,${Buffer.from(p.image).toString('base64')}`
          : null,
      })),
    };
  }
}