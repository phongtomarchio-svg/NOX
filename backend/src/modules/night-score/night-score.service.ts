import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

/** Segnali grezzi che alimentano il punteggio (0..1 ciascuno, normalizzati). */
export interface NightScoreSignals {
  social: number; // volume social / hype
  bookings: number; // tavoli prenotati / capienza
  confirmations: number; // conferme PR + locale
  userActivity: number; // interessati + chat attive
  historical: number; // affluenza storica del locale
  priceValue: number; // rapporto qualità/prezzo
  weather: number; // meteo favorevole
}

const WEIGHTS: Record<keyof NightScoreSignals, number> = {
  social: 0.2,
  bookings: 0.2,
  confirmations: 0.2,
  userActivity: 0.15,
  historical: 0.1,
  priceValue: 0.1,
  weather: 0.05,
};

const clamp01 = (n: number): number => Math.max(0, Math.min(1, n));

/**
 * Calcola il Night Score (0..100) come media pesata dei segnali.
 * Funzione pura → facilmente testabile e indipendente dal DB.
 */
export function computeNightScore(signals: NightScoreSignals): number {
  let score = 0;
  for (const key of Object.keys(WEIGHTS) as (keyof NightScoreSignals)[]) {
    score += clamp01(signals[key]) * WEIGHTS[key];
  }
  return Math.round(score * 100);
}

@Injectable()
export class NightScoreService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Ricalcola e salva il Night Score di un evento dai segnali disponibili nel DB.
   * Versione MVP: usa interessati, conferme, disponibilità tavoli. Gli altri
   * segnali (social/meteo/storico) sono placeholder cablati per gli strati futuri.
   */
  async recomputeForEvent(eventId: string): Promise<number> {
    const event = await this.prisma.event.findUnique({
      where: { id: eventId },
      include: { _count: { select: { interests: true, tables: true } } },
    });
    if (!event) return 0;

    const interested = event._count.interests;
    const tables = event._count.tables;

    const signals: NightScoreSignals = {
      social: 0.3, // TODO: alimentato dall'AI Data Engine
      bookings: clamp01(tables / 10),
      confirmations: (event.prConfirmed ? 0.6 : 0) + (event.venueConfirmed ? 0.4 : 0),
      userActivity: clamp01(interested / 50),
      historical: 0.4, // TODO: storico affluenza locale
      priceValue: 0.5, // TODO: confronto prezzo/categoria
      weather: 0.7, // TODO: meteo provider
    };

    const score = computeNightScore(signals);
    await this.prisma.event.update({ where: { id: eventId }, data: { nightScore: score } });
    return score;
  }
}
