import { registerAs } from '@nestjs/config';

export default registerAs('mail', () => {
  console.log('📧 EMAIL_USER:', process.env.EMAIL_USER);
  console.log('📧 EMAIL_PASS:', process.env.EMAIL_PASS);
  return {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS,
  };
});