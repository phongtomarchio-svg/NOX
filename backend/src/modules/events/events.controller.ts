import { Controller, Get, Param, Post, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { EventsService } from './events.service';
import { NearbyDto } from '../venues/dto/nearby.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../../common/decorators/current-user.decorator';

@ApiTags('events')
@Controller('events')
export class EventsController {
  constructor(private readonly events: EventsService) {}

  @Get('today')
  today() {
    return this.events.today();
  }

  @Get('nearby')
  nearby(@Query() dto: NearbyDto) {
    return this.events.nearby(dto);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.events.findOne(id);
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Post(':id/interested')
  interested(@Param('id') id: string, @CurrentUser() user: AuthUser) {
    return this.events.markInterested(id, user.id);
  }
}
