import { Module, Injectable, Controller, Post, Get, Body, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../../common/decorators/current-user.decorator';

/**
 * STRATO SUCCESSIVO — Stripe.
 * Qui registriamo solo il Payment in stato PENDING. L'integrazione reale
 * (PaymentIntent, webhook firmato, idempotency key, refund) va aggiunta nello
 * strato pagamenti. Lo `stripePaymentId` collega la nostra riga all'intent.
 */
@Injectable()
export class PaymentsService {
  constructor(private readonly prisma: PrismaService) {}

  createIntent(userId: string, amount: number, tableId?: string, eventId?: string) {
    // TODO: stripe.paymentIntents.create({ amount, currency:'eur', ... })
    return this.prisma.payment.create({
      data: { userId, amount, tableId, eventId, status: 'PENDING' },
    });
  }

  history(userId: string) {
    return this.prisma.payment.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });
  }
}

@ApiTags('payments')
@Controller('payments')
class PaymentsController {
  constructor(private readonly payments: PaymentsService) {}

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Post('create-intent')
  createIntent(
    @CurrentUser() user: AuthUser,
    @Body() body: { amount: number; tableId?: string; eventId?: string },
  ) {
    return this.payments.createIntent(user.id, body.amount, body.tableId, body.eventId);
  }

  @Post('webhook')
  webhook() {
    // TODO: verifica firma Stripe (STRIPE_WEBHOOK_SECRET) e aggiorna lo stato.
    return { received: true };
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Get('history')
  history(@CurrentUser() user: AuthUser) {
    return this.payments.history(user.id);
  }
}

@Module({
  controllers: [PaymentsController],
  providers: [PaymentsService],
  exports: [PaymentsService],
})
export class PaymentsModule {}
