import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { VenuesService } from './venues.service';
import { NearbyDto } from './dto/nearby.dto';

@ApiTags('venues')
@Controller('venues')
export class VenuesController {
  constructor(private readonly venues: VenuesService) {}

  @Get('nearby')
  nearby(@Query() dto: NearbyDto) {
    return this.venues.nearby(dto);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.venues.findOne(id);
  }

  @Get(':id/events')
  events(@Param('id') id: string) {
    return this.venues.events(id);
  }
}
