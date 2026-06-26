import { Global, Module } from '@nestjs/common';
import { PrismaService } from './prisma.service';

/** Global così ogni modulo può iniettare PrismaService senza re-importarlo. */
@Global()
@Module({
  providers: [PrismaService],
  exports: [PrismaService],
})
export class PrismaModule {}
