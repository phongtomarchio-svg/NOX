import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

interface CreateGroupInput {
  eventId?: string;
  title: string;
  description?: string;
  groupType?: 'NIGHT' | 'DINNER' | 'PRIVE' | 'APERITIVO';
  maxPeople: number;
  ageMin?: number;
  ageMax?: number;
}

@Injectable()
export class GroupsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(creatorUserId: string, input: CreateGroupInput) {
    if (input.maxPeople < 2) throw new BadRequestException('Un gruppo richiede almeno 2 persone');
    return this.prisma.group.create({
      data: {
        creatorUserId,
        eventId: input.eventId,
        title: input.title,
        description: input.description,
        groupType: input.groupType ?? 'NIGHT',
        maxPeople: input.maxPeople,
        currentPeople: 1,
        ageMin: input.ageMin,
        ageMax: input.ageMax,
        members: { create: { userId: creatorUserId, status: 'CONFIRMED' } },
      },
    });
  }

  /** Gruppi aperti, opzionalmente filtrati per evento. */
  listOpen(eventId?: string) {
    return this.prisma.group.findMany({
      where: { status: 'OPEN', ...(eventId ? { eventId } : {}) },
      include: { _count: { select: { members: true } } },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
  }

  async join(groupId: string, userId: string) {
    return this.prisma.$transaction(async (tx) => {
      const group = await tx.group.findUnique({ where: { id: groupId } });
      if (!group) throw new NotFoundException('Gruppo non trovato');
      if (group.status !== 'OPEN' || group.currentPeople >= group.maxPeople) {
        throw new BadRequestException('Gruppo pieno o chiuso');
      }
      const already = await tx.groupMember.findUnique({
        where: { groupId_userId: { groupId, userId } },
      });
      if (already) throw new BadRequestException('Sei già in questo gruppo');

      await tx.groupMember.create({ data: { groupId, userId, status: 'CONFIRMED' } });
      const current = group.currentPeople + 1;
      return tx.group.update({
        where: { id: groupId },
        data: { currentPeople: current, status: current >= group.maxPeople ? 'FULL' : 'OPEN' },
      });
    });
  }

  async leave(groupId: string, userId: string) {
    return this.prisma.$transaction(async (tx) => {
      const member = await tx.groupMember.findUnique({
        where: { groupId_userId: { groupId, userId } },
      });
      if (!member) throw new NotFoundException('Non sei in questo gruppo');
      await tx.groupMember.delete({ where: { groupId_userId: { groupId, userId } } });
      return tx.group.update({
        where: { id: groupId },
        data: { currentPeople: { decrement: 1 }, status: 'OPEN' },
      });
    });
  }
}
