import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
} from 'typeorm';

export type OtpPurpose = 'signup' | 'reset';

@Entity()
export class Otp {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  email: string;

  @Column()
  otp: string;

  // Keeps a signup code from being used for a password reset (and vice versa)
  @Column({ type: 'varchar', length: 10, default: 'reset' })
  purpose: OtpPurpose;

  // Wrong guesses so far; the code is deleted after too many
  @Column({ default: 0 })
  attempts: number;

  @Column()
  expiresAt: Date;

  @CreateDateColumn()
  createdAt: Date;
}