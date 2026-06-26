import { Module } from '@nestjs/common';
import { Body, Controller, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../../common/decorators/current-user.decorator';

@Injectable()
export class PrsService {
  constructor(private readonly prisma: PrismaService) {}

  /** Crea il profilo PR (in attesa di verifica admin). */
  createProfile(userId: string, displayName: string, instagramUrl?: string) {
    return this.prisma.pr.upsert({
      where: { userId },
      create: { userId, displayName, instagramUrl },
      update: { displayName, instagramUrl },
    });
  }

  /** Conferma evento da parte del PR (aggiorna badge + ricalcolo Night Score a valle). */
  confirmEvent(eventId: string) {
    return this.prisma.event.update({
      where: { id: eventId },
      data: { prConfirmed: true },
    });
  }
}

@ApiTags('prs')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('prs')
class PrsController {
  constructor(private readonly prs: PrsService) {}

  @Post('profile')
  create(
    @CurrentUser() user: AuthUser,
    @Body('displayName') displayName: string,
    @Body('instagramUrl') instagramUrl?: string,
  ) {
    return this.prs.createProfile(user.id, displayName, instagramUrl);
  }

  @Patch('events/:id/confirm')
  confirm(@Param('id') id: string) {
    return this.prs.confirmEvent(id);
  }
}

@Module({
  controllers: [PrsController],
  providers: [PrsService],
  exports: [PrsService],
})
export class PrsModule {}
