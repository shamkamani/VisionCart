export class CreateReviewDto {
  userId: number;
  productId: number;
  comment: string;
  rating: number; // ✅ add this
}