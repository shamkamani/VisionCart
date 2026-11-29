import { NotFoundException } from '@nestjs/common';
import { CartService } from './cart.service';

describe('CartService', () => {
  let service: CartService;
  let cartRepo: any;
  let userRepo: any;
  let productRepo: any;

  beforeEach(() => {
    cartRepo = {
      findOne: jest.fn(),
      create: jest.fn((x: any) => x),
      save: jest.fn(async (x: any) => x),
    };
    userRepo = { findOne: jest.fn().mockResolvedValue({ id: 4 }) };
    productRepo = {
      findOne: jest.fn().mockResolvedValue({ id: 42, price: 54999 }),
    };
    service = new CartService(cartRepo, userRepo, productRepo);
  });

  it('creates a new cart row with the correct total price', async () => {
    cartRepo.findOne.mockResolvedValue(null);
    const result = await service.create({ user: 4, product: 42, quantity: 2 } as any);
    expect(result.quantity).toBe(2);
    expect(result.totalPrice).toBe(109998);
    expect(result.totalOrderPrice).toBe(109998);
  });

  it('merges the quantity when the product is already in the cart', async () => {
    cartRepo.findOne.mockResolvedValue({
      id: 15,
      quantity: 1,
      totalPrice: 54999,
      totalOrderPrice: 54999,
    });
    const result = await service.create({ user: 4, product: 42, quantity: 2 } as any);
    expect(result.quantity).toBe(3);
    expect(result.totalPrice).toBe(164997);
  });

  it('throws NotFoundException when the user does not exist', async () => {
    userRepo.findOne.mockResolvedValue(null);
    await expect(
      service.create({ user: 99, product: 42, quantity: 1 } as any),
    ).rejects.toThrow(NotFoundException);
  });

  it('looks the user up with an undefined id when "user" is missing (documents defect F3)', async () => {
    cartRepo.findOne.mockResolvedValue(null);
    await service.create({ userId: 4, product: 42, quantity: 1 } as any);
    expect(userRepo.findOne).toHaveBeenCalledWith({ where: { id: undefined } });
  });
});