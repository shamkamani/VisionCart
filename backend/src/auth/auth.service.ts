import {
  Injectable,
  UnauthorizedException,
  BadRequestException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { randomInt } from 'crypto';
import { Otp, OtpPurpose } from './entities/otp.entity';

const OTP_TTL_MS = 5 * 60 * 1000; // code is valid for 5 minutes
const VERIFIED_WINDOW_MS = 10 * 60 * 1000; // time allowed to set the new password
const MAX_ATTEMPTS = 5; // wrong guesses before the code is thrown away
const RESEND_COOLDOWN_MS = 30 * 1000; // minimum gap between resends
const VERIFIED_MARKER = '__verified__';

@Injectable()
export class AuthService {
  constructor(
    private jwtService: JwtService,

    @InjectRepository(Otp)
    private otpRepository: Repository<Otp>,
  ) {}

  // =========================
  // JWT TOKEN
  // =========================
  async generateUserToken(userId: number) {
    const accessToken = this.jwtService.sign(
      { id: userId },
      { expiresIn: '1h' },
    );

    return { accessToken };
  }

  // =========================
  // OTP GENERATE
  // =========================
  generateOtp(): string {
    return randomInt(100000, 1000000).toString();
  }

  // =========================
  // OTP SAVE (one active code per email)
  // =========================
  async saveOtp(email: string, otp: string, purpose: OtpPurpose = 'reset') {
    await this.otpRepository.delete({ email });

    return this.otpRepository.save({
      email,
      otp,
      purpose,
      attempts: 0,
      expiresAt: new Date(Date.now() + OTP_TTL_MS),
    });
  }

  // =========================
  // RESEND COOLDOWN
  // =========================
  async assertResendAllowed(email: string) {
    const record = await this.otpRepository.findOne({ where: { email } });

    if (
      record &&
      Date.now() - new Date(record.createdAt).getTime() < RESEND_COOLDOWN_MS
    ) {
      throw new BadRequestException(
        'Please wait a few seconds before requesting another code.',
      );
    }
  }

  // =========================
  // OTP CHECK (shared)
  // =========================
  private async assertOtp(
    email: string,
    otp: string,
    purpose: OtpPurpose,
  ): Promise<Otp> {
    const record = await this.otpRepository.findOne({
      where: { email, purpose },
    });

    if (!record) throw new BadRequestException('OTP not found');

    if (new Date() > record.expiresAt) {
      await this.otpRepository.delete({ email });
      throw new BadRequestException('OTP expired');
    }

    if (record.attempts >= MAX_ATTEMPTS) {
      await this.otpRepository.delete({ email });
      throw new BadRequestException(
        'Too many wrong attempts. Please request a new code.',
      );
    }

    if (record.otp === VERIFIED_MARKER || record.otp !== otp) {
      record.attempts += 1;
      await this.otpRepository.save(record);
      throw new BadRequestException('Invalid OTP');
    }

    return record;
  }

  // =========================
  // PASSWORD RESET: VERIFY OTP
  // =========================
  async verifyOtp(email: string, otp: string) {
    const record = await this.assertOtp(email, otp, 'reset');

    record.otp = VERIFIED_MARKER;
    record.expiresAt = new Date(Date.now() + VERIFIED_WINDOW_MS);

    await this.otpRepository.save(record);
  }

  // =========================
  // PASSWORD RESET: CHECK VERIFIED OTP
  // =========================
  async checkOtpVerified(email: string) {
    const record = await this.otpRepository.findOne({
      where: { email, purpose: 'reset' },
    });

    if (
      !record ||
      record.otp !== VERIFIED_MARKER ||
      new Date() > record.expiresAt
    ) {
      throw new UnauthorizedException('OTP not verified');
    }

    await this.otpRepository.delete({ email });
  }

  // =========================
  // SIGNUP: VERIFY OTP (code is used up on success)
  // =========================
  async verifySignupOtp(email: string, otp: string) {
    await this.assertOtp(email, otp, 'signup');
    await this.otpRepository.delete({ email });
  }
}