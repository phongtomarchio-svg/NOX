import { Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { NearbyDto } from './dto/nearby.dto';

export interface VenueNearby {
  id: string;
  name: string;
  type: string;
  address: string | null;
  latitude: number | null;
  longitude: number | null;
  distance_m: number;
}

@Injectable()
export class VenuesService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Locali entro `radius` metri dal punto, ordinati per distanza.
   * Usa l'indice spaziale GIST tramite ST_DWithin su geography (metri reali,
   * non gradi). La distanza è calcolata con ST_Distance.
   */
  async nearby(dto: NearbyDto): Promise<VenueNearby[]> {
    const point = Prisma.sql`ST_SetSRID(ST_MakePoint(${dto.lng}, ${dto.lat}), 4326)::geography`;
    return this.prisma.$queryRaw<VenueNearby[]>`
      SELECT
        id, name, type::text AS type, address, latitude, longitude,
        ROUND(ST_Distance(location, ${point})::numeric, 0)::float AS distance_m
      FROM venues
      WHERE deleted_at IS NULL
        AND location IS NOT NULL
        AND ST_DWithin(location, ${point}, ${dto.radius})
      ORDER BY location <-> ${point}
      LIMIT ${dto.limit};
    `;
  }

  async findOne(id: string) {
    const venue = await this.prisma.venue.findFirst({ where: { id, deletedAt: null } });
    if (!venue) throw new NotFoundException('Locale non trovato');
    return venue;
  }

  async events(venueId: string) {
    return this.prisma.event.findMany({
      where: { venueId, deletedAt: null, startDatetime: { gte: new Date() } },
      orderBy: { startDatetime: 'asc' },
    });
  }
}
