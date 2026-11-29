import { IsInt, IsOptional, IsString, Min } from 'class-validator';

export class CreateArSessionDto {
  @IsOptional()
  @IsInt()
  userId?: number;

  @IsInt()
  productId: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  durationSeconds?: number;

  @IsOptional()
  @IsString()
  action?: string;
}