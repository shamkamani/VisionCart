import { BadRequestException } from '@nestjs/common';
import { Products } from '../products/entities/product.entity';

export interface CartLine {
  productId: number;
  quantity: number;
}

/** Same rule as the app's ProductModel.effectivePrice. */
export const unitPriceOf = (p: Products): number =>
  p.discount > 0 && Number(p.discountPrice) > 0
    ? Number(p.discountPrice)
    : Number(p.price);

/** Validates cart lines and merges duplicate products. */
export function normalizeLines(lines: CartLine[]): CartLine[] {
  if (!Array.isArray(lines) || lines.length === 0) {
    throw new BadRequestException('Cart is empty');
  }
  const merged = new Map<number, number>();
  for (const l of lines) {
    const id = Number(l.productId);
    const qty = Number(l.quantity);
    if (!Number.isInteger(id) || !Number.isInteger(qty) || qty < 1) {
      throw new BadRequestException('Invalid cart item');
    }
    merged.set(id, (merged.get(id) ?? 0) + qty);
  }
  return [...merged].map(([productId, quantity]) => ({ productId, quantity }));
}

/** Cart total: the sum of unit price x quantity. No shipping fee. */
export function cartTotal(products: Products[], lines: CartLine[]): number {
  return lines.reduce((acc, l) => {
    const p = products.find((x) => x.id === l.productId);
    if (!p) throw new BadRequestException(`Product ${l.productId} not found`);
    return acc + unitPriceOf(p) * l.quantity;
  }, 0);
}