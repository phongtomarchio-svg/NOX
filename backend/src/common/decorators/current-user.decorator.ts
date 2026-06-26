import { createParamDecorator, ExecutionContext } from '@nestjs/common';

export interface AuthUser {
  id: string;
  role: string;
}

/**
 * Estrae l'utente autenticato (impostato da JwtStrategy) dalla request.
 * Uso: `@CurrentUser() user: AuthUser` nei controller protetti.
 */
export const CurrentUser = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext): AuthUser => {
    const req = ctx.switchToHttp().getRequest();
    return req.user as AuthUser;
  },
);
