import { Module, Injectable, Controller, Get, Param, Patch, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard, Roles } from './roles.guard';

@Injectable()
export class AdminService {
  constructor(private readonly prisma: PrismaService) {}

  pendingEvents() {
    return this.prisma.event.findMany({
      where: { prConfirmed: false, venueConfirmed: false, deletedAt: null },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
  }

  approveEvent(id: string) {
    return this.prisma.event.update({ where: { id }, data: { venueConfirmed: true } });
  }

  reports() {
    return this.prisma.report.findMany({
      where: { status: { in: ['OPEN', 'REVIEWING'] } },
      orderBy: { createdAt: 'desc' },
    });
  }
}

@ApiTags('admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('ADMIN')
@Controller('admin')
class AdminController {
  constructor(private readonly admin: AdminService) {}

  @Get('events/pending')
  pending() {
    return this.admin.pendingEvents();
  }

  @Patch('events/:id/approve')
  approve(@Param('id') id: string) {
    return this.admin.approveEvent(id);
  }

  @Get('reports')
  reports() {
    return this.admin.reports();
  }
}

@Module({
  controllers: [AdminController],
  providers: [AdminService],
})
export class AdminModule {}
