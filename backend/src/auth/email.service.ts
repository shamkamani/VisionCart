import { Injectable } from '@nestjs/common';
import * as nodemailer from 'nodemailer';
import { ConfigService } from '@nestjs/config';

const esc = (s: string): string =>
  s.replace(/[&<>"']/g, (c) =>
    ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c] as string),
  );

const money = (n: number): string =>
  `Rs. ${Math.round(n).toLocaleString('en-PK')}`;

@Injectable()
export class EmailService {
  private transporter: nodemailer.Transporter;

  constructor(private configService: ConfigService) {
    this.transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: this.configService.get<string>('EMAIL_USER'),
        pass: this.configService.get<string>('EMAIL_PASS'),
      },
    });
  }

  private header(): string {
    return `
      <tr>
        <td align="center" style="background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%); padding: 36px 40px;">
          <h1 style="margin:0; color:#ffffff; font-size:28px; font-weight:700; letter-spacing:2px;">Vision<span style="color:#f5c26b;">Cart</span></h1>
          <p style="margin:8px 0 0; color:#a0aec0; font-size:13px; letter-spacing:1px;">PREMIUM AR SHOPPING</p>
        </td>
      </tr>`;
  }

  private footer(): string {
    return `
      <tr>
        <td style="padding: 0 40px;">
          <hr style="border:none; border-top:1px solid #edf2f7; margin:0;" />
        </td>
      </tr>
      <tr>
        <td align="center" style="padding: 24px 40px 32px;">
          <p style="margin:0; color:#a0aec0; font-size:12px;">© 2026 VisionCart. All rights reserved.</p>
          <p style="margin:6px 0 0; color:#a0aec0; font-size:12px;">This is an automated email, please do not reply.</p>
        </td>
      </tr>`;
  }

  private wrap(inner: string): string {
    return `
      <!DOCTYPE html>
      <html>
        <head>
          <meta charset="UTF-8" />
          <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        </head>
        <body style="margin:0; padding:0; background-color:#f4f4f4; font-family: 'Segoe UI', Arial, sans-serif;">
          <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f4f4f4; padding: 40px 0;">
            <tr>
              <td align="center">
                <table width="480" cellpadding="0" cellspacing="0" style="background-color:#ffffff; border-radius:16px; overflow:hidden; box-shadow: 0 4px 24px rgba(0,0,0,0.08);">
                  ${inner}
                </table>
              </td>
            </tr>
          </table>
        </body>
      </html>`;
  }

  async sendOTP(email: string, otp: string): Promise<void> {
    const body = `
      ${this.header()}
      <tr>
        <td style="padding: 40px 40px 20px;">
          <h2 style="margin:0 0 12px; color:#1a1a2e; font-size:22px; font-weight:600;">Verification Code</h2>
          <p style="margin:0 0 28px; color:#718096; font-size:15px; line-height:1.6;">
            Use the code below to verify your identity. This code expires in <strong>5 minutes</strong>.
          </p>
          <table width="100%" cellpadding="0" cellspacing="0">
            <tr>
              <td align="center" style="background: linear-gradient(135deg, #f7f8fc 0%, #eef1f7 100%); border-radius:12px; border: 2px dashed #f5c26b; padding: 28px 20px;">
                <p style="margin:0 0 8px; color:#718096; font-size:12px; letter-spacing:2px; text-transform:uppercase;">Your OTP Code</p>
                <p style="margin:0; color:#1a1a2e; font-size:42px; font-weight:800; letter-spacing:12px;">${esc(otp)}</p>
              </td>
            </tr>
          </table>
          <p style="margin:28px 0 0; color:#718096; font-size:13px; line-height:1.6;">
            If you didn't request this code, you can safely ignore this email. Someone may have entered your email by mistake.
          </p>
        </td>
      </tr>
      ${this.footer()}`;

    const mailOptions = {
      from: `"VisionCart" <${this.configService.get<string>('EMAIL_USER')}>`,
      to: email,
      subject: 'Your VisionCart Verification Code',
      html: this.wrap(body),
    };

    try {
      await this.transporter.sendMail(mailOptions);
    } catch (error: unknown) {
      console.error(
        '⚠️ Failed to send OTP email:',
        error instanceof Error ? error.message : error,
      );
      // Rethrow so the controller can tell the app the email was not sent
      throw error;
    }
  }

  async sendOrderConfirmation(
    email: string,
    orderData: {
      id: number;
      items: { name: string | undefined; quantity: number; price: number | undefined }[];
      total: number;
      paymentMethod?: string; // e.g. 'Stripe' | 'COD'
      paymentStatus?: string; // e.g. 'paid' | 'pending'
    },
  ): Promise<void> {
    const itemsRows = orderData.items
      .map(
        (item) => `
          <tr>
            <td style="padding: 12px 16px; color:#1a1a2e; font-size:14px; border-bottom:1px solid #edf2f7;">
              ${esc(item.name ?? 'Unknown Product')}
            </td>
            <td align="center" style="padding: 12px 16px; color:#718096; font-size:14px; border-bottom:1px solid #edf2f7;">
              ${item.quantity}
            </td>
            <td align="right" style="padding: 12px 16px; color:#1a1a2e; font-size:14px; border-bottom:1px solid #edf2f7;">
              ${money((item.price ?? 0) * item.quantity)}
            </td>
          </tr>`,
      )
      .join('');

    const paid = (orderData.paymentStatus ?? '').toLowerCase() === 'paid';
    const paymentLine = orderData.paymentMethod
      ? paid
        ? 'Payment: <strong style="color:#2f855a;">Paid online</strong>'
        : `Payment: <strong>${esc(orderData.paymentMethod === 'COD' ? 'Cash on delivery' : orderData.paymentMethod)}</strong>`
      : '';

    const body = `
      ${this.header()}
      <tr>
        <td style="padding: 40px 40px 20px;">
          <h2 style="margin:0 0 8px; color:#1a1a2e; font-size:22px; font-weight:600;">Order Confirmed!</h2>
          <p style="margin:0 0 28px; color:#718096; font-size:15px; line-height:1.6;">
            Thank you for your purchase. Your order <strong>#${orderData.id}</strong> has been placed successfully.
          </p>
          <table width="100%" cellpadding="0" cellspacing="0" style="border-radius:12px; overflow:hidden; border:1px solid #edf2f7;">
            <thead>
              <tr style="background: linear-gradient(135deg, #f7f8fc 0%, #eef1f7 100%);">
                <th align="left" style="padding: 12px 16px; color:#718096; font-size:12px; letter-spacing:1px; text-transform:uppercase; font-weight:600;">Product</th>
                <th align="center" style="padding: 12px 16px; color:#718096; font-size:12px; letter-spacing:1px; text-transform:uppercase; font-weight:600;">Qty</th>
                <th align="right" style="padding: 12px 16px; color:#718096; font-size:12px; letter-spacing:1px; text-transform:uppercase; font-weight:600;">Price</th>
              </tr>
            </thead>
            <tbody>
              ${itemsRows}
            </tbody>
          </table>
          <table width="100%" cellpadding="0" cellspacing="0" style="margin-top:16px;">
            <tr>
              <td style="color:#718096; font-size:15px;">Total</td>
              <td align="right" style="color:#1a1a2e; font-size:20px; font-weight:800;">
                ${money(orderData.total)}
              </td>
            </tr>
          </table>
          ${paymentLine ? `<p style="margin:16px 0 0; color:#718096; font-size:14px;">${paymentLine}</p>` : ''}
          <p style="margin:28px 0 0; color:#718096; font-size:13px; line-height:1.6;">
            You can follow your order status anytime in the VisionCart app under Orders. If you have any questions, feel free to contact our support team.
          </p>
        </td>
      </tr>
      ${this.footer()}`;

    const mailOptions = {
      from: `"VisionCart" <${this.configService.get<string>('EMAIL_USER')}>`,
      to: email,
      subject: `Order Confirmed #${orderData.id} — Thank you!`,
      html: this.wrap(body),
    };

    try {
      await this.transporter.sendMail(mailOptions);
    } catch (error: unknown) {
      // Don't fail the order because the email failed
      console.error(
        '⚠️ Failed to send order confirmation email:',
        error instanceof Error ? error.message : error,
      );
    }
  }
}
