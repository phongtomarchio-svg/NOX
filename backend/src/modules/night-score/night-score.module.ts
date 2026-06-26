import { Module } from '@nestjs/common';
import { NightScoreService } from './night-score.service';

@Module({
  providers: [NightScoreService],
  exports: [NightScoreService],
})
export class NightScoreModule {}
