import { Controller, Post, Body, Get } from '@nestjs/common';
import { ArSessionService } from './ar-session.service';
import { CreateArSessionDto } from './dto/create-ar-session.dto';

@Controller('ar')
export class ArSessionController {
  constructor(private readonly arSessionService: ArSessionService) {}

  @Post('session/log')
  log(@Body() dto: CreateArSessionDto) {
    return this.arSessionService.log(dto);
  }

  @Get('top-products')
  topProducts() {
    return this.arSessionService.getTopArProducts();
  }

  @Get('count')
  getCount() {
    return this.arSessionService.getSessionCount();
  }
}