import { Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { NearbyDto } from '../venues/dto/nearby.dto';

export interface EventNearby {
  id: string;
  title: string;
  start_datetime: Date;
  event_type: string;
  night_score: number;
  pr_confirmed: boolean;
  venue_id: string;
  venue_name: string;
  distance_m: number;
}

@Injectable()
export class EventsService {
  constructor(private readonly prisma: PrismaService) {}

  /** Eventi che iniziano da ora fino a fine giornata, ordinati per Night Score. */
  today() {
    const now = new Date();
    const endOfDay = new Date(now);
    endOfDay.setHours(23, 59, 59, 999);
    return this.prisma.event.findMany({
      where: { deletedAt: null, startDatetime: { gte: now, lte: endOfDay } },
      orderBy: [{ nightScore: 'desc' }, { startDatetime: 'asc' }],
      include: { venue: { select: { id: true, name: true, type: true, city: true } } },
    });
  }

  /** Eventi futuri il cui locale è entro `radius` metri, ordinati per distanza. */
  async nearby(dto: NearbyDto): Promise<EventNearby[]> {
    const point = Prisma.sql`ST_SetSRID(ST_MakePoint(${dto.lng}, ${dto.lat}), 4326)::geography`;
    return this.prisma.$queryRaw<EventNearby[]>`
      SELECT
        e.id, e.title, e.start_datetime, e.event_type::text AS event_type,
        e.night_score, e.pr_confirmed,
        v.id AS venue_id, v.name AS venue_name,
        ROUND(ST_Distance(v.location, ${point})::numeric, 0)::float AS distance_m
      FROM events e
      JOIN venues v ON v.id = e.venue_id
      WHERE e.deleted_at IS NULL
        AND e.start_datetime >= NOW()
        AND v.location IS NOT NULL
        AND ST_DWithin(v.location, ${point}, ${dto.radius})
      ORDER BY v.location <-> ${point}, e.start_datetime ASC
      LIMIT ${dto.limit};
    `;
  }

  async findOne(id: string) {
    const event = await this.prisma.event.findFirst({
      where: { id, deletedAt: null },
      include: { venue: true },
    });
    if (!event) throw new NotFoundException('Evento non trovato');
    return event;
  }

  /** Marca interesse dell'utente (idempotente grazie all'unique eventId+userId). */
  async markInterested(eventId: string, userId: string) {
    await this.prisma.eventInterest.upsert({
      where: { eventId_userId: { eventId, userId } },
      create: { eventId, userId },
      update: {},
    });
    const count = await this.prisma.eventInterest.count({ where: { eventId } });
    return { interested: true, total: count };
  }
}
