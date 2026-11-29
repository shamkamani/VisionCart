import { Injectable, UnauthorizedException, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { promises as fs } from 'fs';
import { join, extname, basename } from 'path';
import { User } from '../users/entities/user.entity';
import { Products } from '../products/entities/product.entity';
import { OrderDetails } from '../order/entities/orderDetails.entity';
import { Category } from '../category/entities/category.entity';
import { Review } from '../reviews/entities/review.entity';
import { Admin } from './entities/admin_entity';
import { OrderService } from '../order/order.service';

type ProductFiles = { image?: Express.Multer.File[]; model?: Express.Multer.File[] };

const MODEL_DIR = join(process.cwd(), 'uploads', 'models');
const ALLOWED_MODEL_EXT = ['.glb', '.gltf'];

@Injectable()
export class AdminService {

  constructor(
    @InjectRepository(User) private userRepo: Repository<User>,
    @InjectRepository(Products) private productRepo: Repository<Products>,
    @InjectRepository(OrderDetails) private orderRepo: Repository<OrderDetails>,
    @InjectRepository(Category) private categoryRepo: Repository<Category>,
    @InjectRepository(Review) private reviewRepo: Repository<Review>,
    @InjectRepository(Admin) private adminRepo: Repository<Admin>,
    private jwtService: JwtService,
    private orderService: OrderService,
  ) {}

  // ── Admin Auth ──────────────────────────────────────────────────────────────
  async adminLogin(email: string, password: string) {
    const admin = await this.adminRepo
      .createQueryBuilder('admin')
      .addSelect('admin.password')
      .where('admin.email = :email', { email })
      .getOne();

    if (!admin) throw new UnauthorizedException('Invalid credentials');

    const isMatch = await bcrypt.compare(password, admin.password);
    if (!isMatch) throw new UnauthorizedException('Invalid credentials');

    const token = this.jwtService.sign({ id: admin.id }, { expiresIn: '1h' });
    const { password: _, ...adminWithoutPassword } = admin;

    return {
      code: 200,
      message: 'Admin login successful',
      object: token,
      admin: adminWithoutPassword,
    };
  }

  // ── Users ───────────────────────────────────────────────────────────────────
  getAllUsers() { return this.userRepo.find(); }
  updateUser(id: string, data: any) { return this.userRepo.update(id, data); }
  deleteUser(id: string) { return this.userRepo.delete(id); }

  // ── Model file helpers ──────────────────────────────────────────────────────
  private async saveModelFile(file: Express.Multer.File): Promise<string> {
    const ext = extname(file.originalname).toLowerCase();
    if (!ALLOWED_MODEL_EXT.includes(ext)) {
      throw new BadRequestException('3D model must be a .glb or .gltf file');
    }
    await fs.mkdir(MODEL_DIR, { recursive: true });
    const safe = basename(file.originalname).replace(/[^a-zA-Z0-9._-]/g, '_');
    const name = `${Date.now()}-${safe}`;
    await fs.writeFile(join(MODEL_DIR, name), file.buffer);
    return name; // filename only, same as ProductsService; URL is /uploads/models/<name>
  }

  private async removeModelFile(fileName?: string | null) {
    if (!fileName) return;
    try {
      await fs.unlink(join(MODEL_DIR, basename(fileName)));
    } catch {
      /* file already gone, ignore */
    }
  }

  // ── Products ────────────────────────────────────────────────────────────────
  getAllProducts() { return this.productRepo.find({ relations: ['category'] }); }

  async createProduct(data: any, files?: ProductFiles) {
    const category = await this.categoryRepo.findOneBy({
      id: Number(data.categoryId),
    });
    if (!category) throw new NotFoundException('Category not found');

    let image: Buffer | null = null;
    if (files?.image && files.image.length > 0) {
      image = files.image[0].buffer;
    }

    let modelPath: string | null = null;
    if (files?.model && files.model.length > 0) {
      modelPath = await this.saveModelFile(files.model[0]);
    }

    const product = this.productRepo.create({
      title:         data.title,
      description:   data.description,
      price:         Number(data.price),
      stock:         Number(data.stock),
      discount:      Number(data.discount ?? 0),
      discountPrice: Number(data.discountPrice ?? 0),
      // multipart sends booleans as strings, convert explicitly
      isActive:      data.isActive === 'true' || data.isActive === true,
      category,
      image,
      modelPath,
    } as any);
    return this.productRepo.save(product);
  }

  async updateProduct(id: string, data: any, files?: ProductFiles) {
    const product = await this.productRepo.findOne({
      where: { id: Number(id) },
      relations: ['category'],
    });
    if (!product) throw new NotFoundException('Product not found');

    if (data.categoryId) {
      const category = await this.categoryRepo.findOneBy({
        id: Number(data.categoryId),
      });
      if (category) product.category = category;
    }

    if (data.title !== undefined)         product.title         = data.title;
    if (data.description !== undefined)   product.description   = data.description;
    if (data.price !== undefined)         product.price         = Number(data.price);
    if (data.stock !== undefined)         product.stock         = Number(data.stock);
    if (data.discount !== undefined)      product.discount      = Number(data.discount);
    if (data.discountPrice !== undefined) product.discountPrice = Number(data.discountPrice);
    if (data.isActive !== undefined)      product.isActive      = data.isActive === 'true' || data.isActive === true;

    if (files?.image && files.image.length > 0) {
      product.image = files.image[0].buffer;
    }

    if (files?.model && files.model.length > 0) {
      const newPath = await this.saveModelFile(files.model[0]);
      await this.removeModelFile(product.modelPath);
      product.modelPath = newPath;
    }

    return this.productRepo.save(product);
  }

  async deleteProduct(id: string) {
    const product = await this.productRepo.findOneBy({ id: Number(id) });
    const result = await this.productRepo.delete(id);
    if (product) await this.removeModelFile(product.modelPath);
    return result;
  }

  // ── Categories ──────────────────────────────────────────────────────────────
  createCategory(data: any) {
    const category = this.categoryRepo.create(data);
    return this.categoryRepo.save(category);
  }
  updateCategory(id: string, data: any) { return this.categoryRepo.update(id, data); }
  deleteCategory(id: string) { return this.categoryRepo.delete(id); }

  // ── Orders ──────────────────────────────────────────────────────────────────
  getAllOrders() { return this.orderRepo.find({ relations: ['user'] }); }

  // Goes through OrderService: validates the status, writes status history,
  // restocks and refunds online payments when cancelling.
  updateOrderStatus(id: number, status: string, note?: string) {
    return this.orderService.updateStatus(Number(id), status, note);
  }

  // ── Reviews ─────────────────────────────────────────────────────────────────
  getAllReviews() { return this.reviewRepo.find({ relations: ['user', 'product'] }); }
  deleteReview(id: string) { return this.reviewRepo.delete(id); }

  // ── Dashboard Stats ─────────────────────────────────────────────────────────
  async getDashboardStats() {
    const totalUsers    = await this.userRepo.count();
    const totalOrders   = await this.orderRepo.count();
    const totalProducts = await this.productRepo.count();

    const pendingOrders   = await this.orderRepo.count({ where: { status: 'pending' } });
    const deliveredOrders = await this.orderRepo.count({ where: { status: 'delivered' } });
    const cancelledOrders = await this.orderRepo.count({ where: { status: 'cancelled' } });

    return {
      totalUsers,
      totalOrders,
      totalProducts,
      totalCategories: await this.categoryRepo.count(),
      totalRevenue:    0,
      pendingOrders,
      deliveredOrders,
      cancelledOrders,
      arSessionCount:  0,
      revenueChart:    [],
    };
  }
}