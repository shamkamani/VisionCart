// export class CreateProductDto {
//     title: string;
//     description: string;
//     price: number;
//     stock: number;
//     image: string;
//     model: string;
//     // discount: number;
//     // discountPrice: number;
//     categoryId: number; 
//   }
  

export class CreateProductDto {
  title: string;
  description: string;
  price: number;
  stock: number;
  categoryId: number;
  discount: number;
  discountPrice: number;
  isActive: boolean;
}
