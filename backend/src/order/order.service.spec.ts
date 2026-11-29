import { BadRequestException, NotFoundException } from '@nestjs/common';

jest.mock('./pricing', () => ({
  normalizeLines: jest.fn(),
  cartTotal: jest.fn(),
  unitPriceOf: jest.fn(),
}));

import { OrderService } from './order.service';
import { cartTotal, normalizeLines, unitPriceOf } from './pricing';

const dto: any = {
  userId: 4,
  firstName: 'Test',
  lastName: 'User',
  email: 'testuser@example.com',
  mobileNo: '03001234567',
  address: '123 Sample Street',
  city: 'Karachi',
  paymentType: 'COD',
  products: [{ productId: 42, quantity: 2 }],
};

describe('OrderService.placeOrder', () => {
  let service: OrderService;
  let product: any;
  let manager: any;
  let productRepo: any;

  beforeEach(() => {
    product = { id: 42, title: 'Sofa', stock: 5 };
    (normalizeLines as jest.Mock).mockReturnValue([{ productId: 42, quantity: 2 }]);
    (cartTotal as jest.Mock).mockReturnValue(100);
    (unitPriceOf as jest.Mock).mockReturnValue(50);

    manager = {
      find: jest.fn().mockResolvedValue([product]),
      create: jest.fn((_entity: any, data: any) => data),
      save: jest.fn(async (_entity: any, data: any) => ({ id: 99, ...data })),
    };
    const dataSource = { transaction: jest.fn(async (cb: any) => cb(manager)) };
    const orderRepo = {
      findOne: jest.fn().mockResolvedValue({
        id: 99,
        email: 'testuser@example.com',
        total: 100,
        paymentType: 'COD',
        paymentStatus: 'unpaid',
        items: [{ title: 'Sofa', quantity: 2, unitPrice: 50 }],
        user: { id: 4, password: 'secret' },
      }),
    };
    productRepo = { findBy: jest.fn().mockResolvedValue([product]) };
    const email = { sendOrderConfirmation: jest.fn().mockResolvedValue(undefined) };
    const config = { get: jest.fn().mockReturnValue(0) };
    const payments = { assertPaidIntent: jest.fn(), refundSafely: jest.fn() };

    service = new OrderService(
      orderRepo as any,
      productRepo as any,
      dataSource as any,
      email as any,
      payments as any,
      config as any,
    );
  });

  it('decreases the stock of each ordered product', async () => {
    const result = await service.placeOrder(dto);
    expect(product.stock).toBe(3);
    expect(result.message).toBe('Order placed successfully');
  });

  it('removes the password from the returned order user', async () => {
    const result = await service.placeOrder(dto);
    expect((result.order.user as any).password).toBeUndefined();
  });

  it('rejects the order when the stock is too low and leaves the stock unchanged', async () => {
    product.stock = 1;
    await expect(service.placeOrder(dto)).rejects.toThrow('Insufficient stock for Sofa');
    expect(product.stock).toBe(1);
  });

  it('throws NotFoundException when a product does not exist', async () => {
    productRepo.findBy.mockResolvedValue([]);
    await expect(service.placeOrder(dto)).rejects.toThrow(NotFoundException);
  });

  it('throws BadRequestException when a required field is empty', async () => {
    await expect(service.placeOrder({ ...dto, email: '' })).rejects.toThrow(
      BadRequestException,
    );
  });
});