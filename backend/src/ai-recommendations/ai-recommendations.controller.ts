import {
  Controller,
  Get,
  Query,
  UseGuards,
  Req,
  ParseIntPipe,
  DefaultValuePipe,
} from '@nestjs/common';
import { AiRecommendationsService } from './ai-recommendations.service';
import { AuthGuard } from '../auth/auth.guard';

const MAX_LIMIT = 20;

// A missing limit becomes 10; any value is kept between 1 and MAX_LIMIT.
function clampLimit(limit: number): number {
  return Math.min(Math.max(limit, 1), MAX_LIMIT);
}

@Controller('ai')
@UseGuards(AuthGuard)
export class AiRecommendationsController {
  constructor(private readonly aiService: AiRecommendationsService) {}

  // GET /ai/recommendations?limit=10   (F14: limit is now optional and capped)
  @Get('recommendations')
  getRecommendations(
    @Req() req,
    @Query('limit', new DefaultValuePipe(10), ParseIntPipe) limit: number,
  ) {
    return this.aiService.getRecommendations(req.user.id, clampLimit(limit));
  }

  // GET /ai/rules?limit=10   (F10, F12: reports which rules the service applied)
  @Get('rules')
  getRules(
    @Req() req,
    @Query('limit', new DefaultValuePipe(10), ParseIntPipe) limit: number,
  ) {
    return this.aiService.getRules(req.user.id, clampLimit(limit));
  }

  // GET /ai/preferences
  @Get('preferences')
  getPreferences(@Req() req) {
    return this.aiService.getUserPreferences(req.user.id);
  }
}