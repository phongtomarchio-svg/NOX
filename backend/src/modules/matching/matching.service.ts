import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

export interface MatchProfile {
  age?: number | null;
  budgetMin?: number | null;
  budgetMax?: number | null;
  music: string[];
  languages: string[];
  interests: string[];
  trustScore: number; // 0..100
}

const overlap = (a: string[], b: string[]): number => {
  if (a.length === 0 || b.length === 0) return 0;
  const set = new Set(a);
  const common = b.filter((x) => set.has(x)).length;
  return common / Math.max(a.length, b.length);
};

const ageAffinity = (a?: number | null, b?: number | null): number => {
  if (a == null || b == null) return 0.5;
  const diff = Math.abs(a - b);
  return Math.max(0, 1 - diff / 15); // oltre 15 anni di differenza → 0
};

const budgetAffinity = (a: MatchProfile, b: MatchProfile): number => {
  const am = a.budgetMax ?? a.budgetMin;
  const bm = b.budgetMax ?? b.budgetMin;
  if (am == null || bm == null) return 0.5;
  const diff = Math.abs(am - bm);
  return Math.max(0, 1 - diff / Math.max(am, bm, 1));
};

/**
 * Punteggio di compatibilità 0..1 tra due profili. Funzione pura → testabile.
 * Pesi: musica 0.30, interessi 0.20, età 0.20, budget 0.15, lingua 0.10, trust 0.05.
 */
export function compatibility(a: MatchProfile, b: MatchProfile): number {
  return (
    overlap(a.music, b.music) * 0.3 +
    overlap(a.interests, b.interests) * 0.2 +
    ageAffinity(a.age, b.age) * 0.2 +
    budgetAffinity(a, b) * 0.15 +
    overlap(a.languages, b.languages) * 0.1 +
    (b.trustScore / 100) * 0.05
  );
}

@Injectable()
export class MatchingService {
  constructor(private readonly prisma: PrismaService) {}

  private toProfile(u: {
    birthDate: Date | null;
    budgetMin: number | null;
    budgetMax: number | null;
    musicPreferences: string[];
    languages: string[];
    interests: string[];
    trustScore: number;
  }): MatchProfile {
    const age = u.birthDate
      ? Math.floor((Date.now() - u.birthDate.getTime()) / (365.25 * 864e5))
      : null;
    return {
      age,
      budgetMin: u.budgetMin,
      budgetMax: u.budgetMax,
      music: u.musicPreferences,
      languages: u.languages,
      interests: u.interests,
      trustScore: u.trustScore,
    };
  }

  /**
   * Persone più compatibili con l'utente (MVP: pool degli interessati allo stesso
   * evento). Negli strati futuri il pool sarà filtrato per distanza/disponibilità.
   */
  async suggestPeople(userId: string, eventId: string, limit = 10) {
    const me = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!me) return [];

    const candidates = await this.prisma.user.findMany({
      where: {
        id: { not: userId },
        deletedAt: null,
        eventInterests: { some: { eventId } },
      },
      take: 100,
    });

    const myProfile = this.toProfile(me);
    return candidates
      .map((c) => ({
        userId: c.id,
        name: c.name,
        score: Math.round(compatibility(myProfile, this.toProfile(c)) * 100),
      }))
      .sort((a, b) => b.score - a.score)
      .slice(0, limit);
  }
}
