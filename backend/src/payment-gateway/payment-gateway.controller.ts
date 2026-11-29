import { Controller, Post, Body, HttpCode, Req, Res, Get, HttpException, HttpStatus } from '@nestjs/common';
import { PaymentGatewayService } from './payment-gateway.service';

@Controller('payment-gateway')
export class PaymentGatewayController {
  constructor(private readonly paymentGatewayService: PaymentGatewayService) {}

  @Get()
  async getAllPayments() {
    return await this.paymentGatewayService.getAllPayments();
  }

  /**
   * Body: { userId: number, items: [{ productId: number, quantity: number }] }
   * The amount is calculated on the server (PKR).
   */
  @Post('create-intent')
  async createPaymentIntent(
    @Body() body: { userId: number; items: { productId: number; quantity: number }[] },
  ) {
    if (!body?.userId || !Array.isArray(body.items)) {
      throw new HttpException('userId and items are required', HttpStatus.BAD_REQUEST);
    }
    return this.paymentGatewayService.createPaymentIntent(Number(body.userId), body.items);
  }

  @Post('webhook')
  @HttpCode(200)
  async handleWebhook(@Req() req, @Res() res) {
    try {
      const sig = req.headers['stripe-signature'];
      if (!sig) {
        return res.status(400).json({ message: 'Missing stripe-signature header' });
      }
      const event = this.paymentGatewayService.constructWebhook(req.rawBody, sig);
      await this.paymentGatewayService.handleWebhook(event);
      return res.status(200).json({ received: true });
    } catch (err) {
      const error = err as Error;
      console.error('❌ Webhook error:', error.message);
      return res.status(400).json({ message: `Webhook Error: ${error.message}` });
    }
  }
}
