import { Module, Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

/**
 * AI DATA ENGINE — STRATO SUCCESSIVO (il più delicato: legale + qualità dati).
 *
 * Pipeline prevista (ogni stadio è un'unità isolata e testabile):
 *   1. Source connector  → recupera contenuti (API ufficiali quando esistono;
 *      altrimenti scraping controllato rispettando robots.txt e rate limit).
 *   2. AI extractor       → LLM struttura il testo grezzo in un EventDraft.
 *   3. Geocoder           → indirizzo → lat/lng.
 *   4. Deduper            → fonde eventi uguali da fonti diverse.
 *   5. Confidence scorer  → affidabilità (fonte + completezza campi).
 *   6. Upserter           → salva come evento NON confermato (badge), in attesa
 *      di conferma PR/locale.
 *
 * Qui definiamo solo i contratti; le implementazioni reali (Playwright/Apify,
 * OpenAI, provider geocoding) arrivano nello strato ingestion.
 */
export interface RawSourceItem {
  sourceType: string; // mappa su SourceType
  sourceUrl: string;
  rawText: string;
  fetchedAt: Date;
}

export interface EventDraft {
  title: string;
  venueName: string;
  address?: string;
  latitude?: number;
  longitude?: number;
  startDatetime?: string;
  endDatetime?: string;
  priceMin?: number;
  priceMax?: number;
  musicType?: string;
  djs?: string[];
  ageTargetMin?: number;
  dressCode?: string;
  bookingUrl?: string;
  instagram?: string;
  confidence: number; // 0..1
}

@Injectable()
export class IngestionService {
  private readonly logger = new Logger(IngestionService.name);
  constructor(private readonly prisma: PrismaService) {}

  /** Punto di ingresso del pipeline (stub: cablato, non ancora implementato). */
  async ingest(_items: RawSourceItem[]): Promise<{ created: number; skipped: number }> {
    this.logger.warn('IngestionService.ingest: stub — implementare nello strato AI Data Engine');
    return { created: 0, skipped: 0 };
  }
}

@Module({
  providers: [IngestionService],
  exports: [IngestionService],
})
export class IngestionModule {}
