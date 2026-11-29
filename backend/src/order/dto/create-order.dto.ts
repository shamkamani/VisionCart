export class OrderItemDto {
  productId: number;
  quantity: number;
  /** Ignored by the server. Prices are always recalculated from the database. */
  totalPrice?: number;
}

export class OrderDetailsDto {
  firstName: string;
  lastName: string;
  email: string;
  mobileNo: string;
  address: string;
  city: string;
  state?: string;
  /** 'Stripe' (online) or 'COD' */
  paymentType: string;
  /** Required when paymentType is online: the succeeded PaymentIntent id. */
  paymentIntentId?: string;
  userId: number;

  products: OrderItemDto[];
}
