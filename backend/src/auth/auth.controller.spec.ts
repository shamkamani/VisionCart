import * as bcrypt from 'bcryptjs';
import { AuthController } from './auth.controller';

describe('AuthController.login', () => {
  let controller: AuthController;
  let userService: any;
  let authService: any;
  let hash: string;

  const credentials = { email: 'testuser@example.com', password: 'Test@12345' };
  const makeUser = (extra: any = {}) => ({
    id: 3,
    email: credentials.email,
    password: hash,
    isVerified: true,
    firstName: 'Test',
    ...extra,
  });

  beforeAll(async () => {
    hash = await bcrypt.hash(credentials.password, 4);
  });

  beforeEach(() => {
    userService = { findByEmail: jest.fn() };
    authService = {
      generateUserToken: jest.fn().mockResolvedValue({ accessToken: 'jwt-token' }),
    };
    controller = new AuthController(authService, userService, {} as any, {} as any);
  });

  it('rejects a wrong password and returns no token', async () => {
    userService.findByEmail.mockResolvedValue(makeUser());
    const res: any = await controller.login({ ...credentials, password: 'WrongPass@999' });
    expect(res.code).toBe(400);
    expect(res.message).toBe('Wrong credentials');
    expect(res.object).toBeNull();
  });

  it('rejects an unknown email with the same message', async () => {
    userService.findByEmail.mockResolvedValue(null);
    const res: any = await controller.login(credentials);
    expect(res.code).toBe(400);
    expect(res.message).toBe('Wrong credentials');
  });

  it('returns a token and removes the password for correct credentials', async () => {
    userService.findByEmail.mockResolvedValue(makeUser());
    const res: any = await controller.login(credentials);
    expect(res.code).toBe(200);
    expect(res.object).toBe('jwt-token');
    expect(res.user.password).toBeUndefined();
  });

  it('refuses an account that is not verified with code 403', async () => {
    userService.findByEmail.mockResolvedValue(makeUser({ isVerified: false }));
    const res: any = await controller.login(credentials);
    expect(res.code).toBe(403);
    expect(res.object).toBeNull();
  });
});