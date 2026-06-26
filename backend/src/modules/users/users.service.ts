import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

const PUBLIC_USER_SELECT = {
  id: true,
  name: true,
  city: true,
  profilePhoto: true,
  bio: true,
  interests: true,
  musicPreferences: true,
  verificationStatus: true,
  trustScore: true,
} as const;

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  /** Profilo completo dell'utente loggato (dati privati inclusi). */
  async me(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        ...PUBLIC_USER_SELECT,
        email: true,
        phone: true,
        birthDate: true,
        gender: true,
        budgetMin: true,
        budgetMax: true,
        languages: true,
        emailVerified: true,
        phoneVerified: true,
      },
    });
    if (!user) throw new NotFoundException('Utente non trovato');
    return user;
  }

  /** Profilo pubblico di un altro utente (nessun dato sensibile o posizione). */
  async publicProfile(id: string) {
    const user = await this.prisma.user.findFirst({
      where: { id, deletedAt: null },
      select: PUBLIC_USER_SELECT,
    });
    if (!user) throw new NotFoundException('Utente non trovato');
    return user;
  }

  async report(reporterId: string, reportedUserId: string, reason: string) {
    return this.prisma.report.create({
      data: { reporterUserId: reporterId, reportedUserId, reason },
      select: { id: true, status: true },
    });
  }
}
