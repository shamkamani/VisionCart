import {
  Controller,
  Post,
  Get,
  Delete,
  Param,
  ParseIntPipe,
  UseGuards,
  Req,
} from '@nestjs/common';
import { WishlistService } from './wishlist.service';
import { AuthGuard } from '../auth/auth.guard';

@Controller('wishlist')
@UseGuards(AuthGuard)
export class WishlistController {
  constructor(private readonly wishlistService: WishlistService) {}

  // POST /wishlist/add/:productId
  @Post('add/:productId')
  add(
    @Param('productId', ParseIntPipe) productId: number,
    @Req() req,
  ) {
    return this.wishlistService.add(req.user.id, productId);
  }

  // GET /wishlist
  @Get()
  getByUser(@Req() req) {
    return this.wishlistService.getByUser(req.user.id);
  }

  // DELETE /wishlist/remove/:productId
  @Delete('remove/:productId')
  remove(
    @Param('productId', ParseIntPipe) productId: number,
    @Req() req,
  ) {
    return this.wishlistService.remove(req.user.id, productId);
  }

  // GET /wishlist/check/:productId
  @Get('check/:productId')
  check(
    @Param('productId', ParseIntPipe) productId: number,
    @Req() req,
  ) {
    return this.wishlistService.isWishlisted(req.user.id, productId);
  }
}