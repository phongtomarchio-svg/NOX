import { Injectable } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';

/** Guard JWT riutilizzabile: `@UseGuards(JwtAuthGuard)` sui route protetti. */
@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {}
