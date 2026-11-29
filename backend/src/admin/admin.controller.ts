import { Controller, Get, Post, Patch, Delete, Param, Body, UseGuards, UseInterceptors, UploadedFiles } from '@nestjs/common';
import { FileFieldsInterceptor } from '@nestjs/platform-express';
import { AdminService } from './admin.service';
import { AdminGuard } from './guards/admin.guard';
import { AuthGuard } from '../auth/auth.guard';

type ProductFiles = { image?: Express.Multer.File[]; model?: Express.Multer.File[] };

@Controller('admin')
@UseGuards(AuthGuard, AdminGuard)
export class AdminController {

  constructor(private readonly adminService: AdminService) {}

  // ── Users ──
  @Get('users')
  getAllUsers() { return this.adminService.getAllUsers(); }

  @Patch('users/:id')
  updateUser(@Param('id') id: string, @Body() body: any) {
    return this.adminService.updateUser(id, body);
  }

  @Delete('users/:id')
  deleteUser(@Param('id') id: string) { return this.adminService.deleteUser(id); }

  // ── Products ──
  @Get('products')
  getAllProducts() { return this.adminService.getAllProducts(); }

  @Post('products')
  @UseInterceptors(
    FileFieldsInterceptor([
      { name: 'image', maxCount: 1 },
      { name: 'model', maxCount: 1 },
    ]),
  )
  createProduct(@Body() body: any, @UploadedFiles() files: ProductFiles) {
    return this.adminService.createProduct(body, files);
  }

  @Patch('products/:id')
  @UseInterceptors(
    FileFieldsInterceptor([
      { name: 'image', maxCount: 1 },
      { name: 'model', maxCount: 1 },
    ]),
  )
  updateProduct(
    @Param('id') id: string,
    @Body() body: any,
    @UploadedFiles() files: ProductFiles,
  ) {
    return this.adminService.updateProduct(id, body, files);
  }

  @Delete('products/:id')
  deleteProduct(@Param('id') id: string) { return this.adminService.deleteProduct(id); }

  // ── Categories ──
  @Post('categories')
  createCategory(@Body() body: any) { return this.adminService.createCategory(body); }

  @Patch('categories/:id')
  updateCategory(@Param('id') id: string, @Body() body: any) {
    return this.adminService.updateCategory(id, body);
  }

  @Delete('categories/:id')
  deleteCategory(@Param('id') id: string) { return this.adminService.deleteCategory(id); }

  // ── Orders ──
  @Get('orders')
  getAllOrders() { return this.adminService.getAllOrders(); }

  @Patch('orders/:id')
  updateOrder(@Param('id') id: string, @Body() body: any) {
    return this.adminService.updateOrderStatus(+id, body.status);
  }

  @Patch('orders/:id/status')
  updateOrderStatus(@Param('id') id: string, @Body('status') status: string) {
    return this.adminService.updateOrderStatus(+id, status);
  }

  // ── Reviews ──
  @Get('reviews')
  getAllReviews() { return this.adminService.getAllReviews(); }

  @Delete('reviews/:id')
  deleteReview(@Param('id') id: string) { return this.adminService.deleteReview(id); }

  // ── Dashboard stats ──
  @Get('stats')
  getStats() { return this.adminService.getDashboardStats(); }
}