import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

interface CreateTableInput {
  eventId: string;
  title: string;
  totalSeats: number;
  priceTotal: number;
  ageMin?: number;
  ageMax?: number;
}

@Injectable()
export class TablesService {
  constructor(private readonly prisma: PrismaService) {}

  async create(creatorUserId: string, input: CreateTableInput) {
    if (input.totalSeats < 1) throw new BadRequestException('Posti non validi');
    return this.prisma.table.create({
      data: {
        eventId: input.eventId,
        creatorUserId,
        title: input.title,
        totalSeats: input.totalSeats,
        availableSeats: input.totalSeats - 1, // il creatore occupa 1 posto
        priceTotal: input.priceTotal,
        pricePerPerson: Math.round(input.priceTotal / input.totalSeats),
        ageMin: input.ageMin,
        ageMax: input.ageMax,
        members: { create: { userId: creatorUserId, status: 'CONFIRMED' } },
      },
      include: { members: true },
    });
  }

  listByEvent(eventId: string) {
    return this.prisma.table.findMany({
      where: { eventId, status: 'OPEN' },
      include: { _count: { select: { members: true } } },
      orderBy: { createdAt: 'desc' },
    });
  }

  /** Unione atomica: blocca la riga, verifica posti, decrementa e iscrive. */
  async join(tableId: string, userId: string) {
    return this.prisma.$transaction(async (tx) => {
      const table = await tx.table.findUnique({ where: { id: tableId } });
      if (!table) throw new NotFoundException('Tavolo non trovato');
      if (table.status !== 'OPEN' || table.availableSeats <= 0) {
        throw new BadRequestException('Tavolo pieno o non disponibile');
      }
      const already = await tx.tableMember.findUnique({
        where: { tableId_userId: { tableId, userId } },
      });
      if (already) throw new BadRequestException('Già iscritto a questo tavolo');

      await tx.tableMember.create({ data: { tableId, userId, status: 'CONFIRMED' } });
      const available = table.availableSeats - 1;
      return tx.table.update({
        where: { id: tableId },
        data: { availableSeats: available, status: available === 0 ? 'FULL' : 'OPEN' },
      });
    });
  }

  async leave(tableId: string, userId: string) {
    return this.prisma.$transaction(async (tx) => {
      const member = await tx.tableMember.findUnique({
        where: { tableId_userId: { tableId, userId } },
      });
      if (!member) throw new NotFoundException('Non sei in questo tavolo');
      await tx.tableMember.delete({ where: { tableId_userId: { tableId, userId } } });
      const table = await tx.table.update({
        where: { id: tableId },
        data: { availableSeats: { increment: 1 }, status: 'OPEN' },
      });
      return table;
    });
  }
}
