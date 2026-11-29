import { Body, Controller, Post, HttpCode } from '@nestjs/common';
import { AuthService } from './auth.service';
import { UsersService } from 'src/users/users.service';
import { EmailService } from './email.service';
import { AdminService } from 'src/admin/admin.service';
import * as bcrypt from 'bcryptjs';
import { CreateUserDto } from 'src/users/Dto/CreateUserDto';
import { OtpPurpose } from './entities/otp.entity';

@Controller('auth')
export class AuthController {
  constructor(
    private readonly authService: AuthService,
    private readonly userService: UsersService,
    private readonly emailService: EmailService,
    private readonly adminService: AdminService,
  ) {}

  // Generate, store and email a code. Throws if the email could not be sent.
  private async issueOtp(email: string, purpose: OtpPurpose) {
    const otp = this.authService.generateOtp();
    await this.authService.saveOtp(email, otp, purpose);
    await this.emailService.sendOTP(email, otp);
  }

  // REGISTER (creates an unverified account and emails a signup code)
  @Post('register')
  async register(@Body() body: CreateUserDto) {
    try {
      const existingUser = await this.userService.findByEmail(body.email);

      if (existingUser && existingUser.isVerified) {
        return { code: 400, message: 'User already exists', object: null };
      }

      const hashedPassword = await bcrypt.hash(body.password, 10);

      let user;
      if (existingUser) {
        // Earlier signup was never verified: update it and send a fresh code
        await this.userService.update(existingUser.id, {
          password: hashedPassword,
          firstName: body.firstName,
          lastName: body.lastName,
          phone: body.phone,
        });
        user = await this.userService.findByEmail(body.email);
      } else {
        user = await this.userService.createUser({
          email: body.email,
          password: hashedPassword,
          firstName: body.firstName,
          lastName: body.lastName,
          phone: body.phone,
        });
      }

      if (!user) {
        return { code: 500, message: 'Could not create account', object: null };
      }

      try {
        await this.issueOtp(body.email, 'signup');
      } catch {
        return {
          code: 500,
          message:
            'Could not send the verification email. Please try again.',
          object: null,
        };
      }

      const { password, ...userWithoutPassword } = user;

      return {
        code: 201,
        message: 'Account created. A verification code was sent to your email.',
        object: userWithoutPassword,
      };
    } catch (err: any) {
      return { code: 500, message: err.message, object: null };
    }
  }

  // VERIFY SIGNUP OTP (marks the account verified and logs the user in)
  @Post('verifySignupOtp')
  async verifySignupOtp(@Body() body: { email: string; otp: string }) {
    const user = await this.userService.findByEmail(body.email);

    if (!user) {
      return {
        code: 404,
        message: 'No account found with this email.',
        object: null,
      };
    }

    if (user.isVerified) {
      return {
        code: 400,
        message: 'Account already verified. Please log in.',
        object: null,
      };
    }

    await this.authService.verifySignupOtp(body.email, body.otp);
       await this.userService.update(user.id, { isVerified: true } as any);

    const token = await this.authService.generateUserToken(user.id);
    const { password, ...userWithoutPassword } = user;

    return {
      code: 200,
      message: 'Email verified successfully.',
      object: token.accessToken,
      user: { ...userWithoutPassword, isVerified: true },
    };
  }

  // RESEND SIGNUP OTP
  @Post('resendSignupOtp')
  async resendSignupOtp(@Body('email') email: string) {
    const user = await this.userService.findByEmail(email);

    if (!user) {
      return { code: 404, message: 'No account found with this email.' };
    }

    if (user.isVerified) {
      return {
        code: 400,
        message: 'Account already verified. Please log in.',
      };
    }

    await this.authService.assertResendAllowed(email);

    try {
      await this.issueOtp(email, 'signup');
    } catch {
      return {
        code: 500,
        message: 'Could not send the verification email. Please try again.',
      };
    }

    return { code: 200, message: 'A new code was sent to your email.' };
  }

  // LOGIN
  @Post('login')
  async login(@Body() body: { email: string; password: string }) {
    const user = await this.userService.findByEmail(body.email);

    if (!user) {
      return { code: 400, message: 'Wrong credentials', object: null };
    }

    const isMatch = await bcrypt.compare(body.password, user.password);

    if (!isMatch) {
      return { code: 400, message: 'Wrong credentials', object: null };
    }

    if (!user.isVerified) {
      return {
        code: 403,
        message: 'Please verify your email before logging in.',
        object: null,
      };
    }

    const token = await this.authService.generateUserToken(user.id);
    const { password, ...userWithoutPassword } = user;

    return {
      code: 200,
      message: 'Login successful',
      object: token.accessToken,
      user: userWithoutPassword,
    };
  }

  // ADMIN LOGIN
  @Post('admin/login')
  @HttpCode(200)
  async adminLogin(@Body() body: { email: string; password: string }) {
    try {
      return await this.adminService.adminLogin(body.email, body.password);
    } catch (err: any) {
      return { code: 500, message: err.message, object: null };
    }
  }

  // SEND OTP (password reset)
  @Post('sendOtp')
  async sendOtp(@Body('email') email: string) {
    const user = await this.userService.findByEmail(email);

    if (!user) {
      return { code: 404, message: 'No account found with this email.' };
    }

    try {
      await this.issueOtp(email, 'reset');
    } catch {
      return {
        code: 500,
        message: 'Could not send the verification email. Please try again.',
      };
    }

    return { code: 200, message: 'OTP sent to email.' };
  }

  // VERIFY OTP (password reset)
  @Post('verifyOtp')
  async verifyOtp(@Body() body: { email: string; otp: string }) {
    await this.authService.verifyOtp(body.email, body.otp);
    return { code: 200, message: 'OTP verified successfully.' };
  }

  // RESET PASSWORD
  @Post('resetPassword')
  async resetPassword(@Body() body: { email: string; newPassword: string }) {
    if (!body.email || !body.newPassword) {
      return { code: 400, message: 'Email and newPassword are required' };
    }

    await this.authService.checkOtpVerified(body.email);

    const user = await this.userService.findByEmail(body.email);

    if (!user) {
      return { code: 404, message: 'User not found.' };
    }

    const hashed = await bcrypt.hash(body.newPassword, 10);
    await this.userService.update(user.id, { password: hashed });

    return { code: 200, message: 'Password reset successfully.' };
  }
}