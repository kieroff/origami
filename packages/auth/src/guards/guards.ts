// ============================================================
// @origami/auth — Guards
// ============================================================

import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC_KEY, ROLES_KEY, SCOPES_KEY } from '../constants.js';
import { TokenService } from '../tokens/token.service.js';
import { SessionService } from '../sessions/session.service.js';
import type { AuthenticatedUser } from '../types.js';

/**
 * JWT Auth Guard — valida access token RS256 e sessão
 *
 * Uso: registrar como APP_GUARD global ou usar @UseGuards(JwtAuthGuard)
 *
 * Injeção de dependências: o guard recebe TokenService e SessionService
 * via factory no módulo que o consome.
 */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly tokenService: TokenService,
    private readonly sessionService: SessionService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    // Verificar rotas públicas
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const request = context.switchToHttp().getRequest();
    const token = this.extractToken(request);

    if (!token) {
      throw new UnauthorizedException('Missing authorization token');
    }

    try {
      // 1. Verificar JWT (assinatura RS256, expiração, revogação)
      const payload = await this.tokenService.verify(token);

      // 2. Verificar sessão ativa no Redis
      if (payload.sid) {
        const session = await this.sessionService.findById(payload.sid);
        if (!session) {
          throw new UnauthorizedException('Session expired');
        }
        // Touch assíncrono (não bloqueia)
        this.sessionService.touch(payload.sid).catch(() => {});
      }

      // 3. Montar objeto de usuário autenticado
      const user: AuthenticatedUser = {
        id: payload.sub,
        email: payload.email,
        role: payload.role,
        sessionId: payload.sid,
        channel: payload.aud,
        tenantId: payload.tid,
        scopes: payload.scopes ?? [],
      };

      request.user = user;
      return true;
    } catch (error) {
      if (error instanceof UnauthorizedException) throw error;
      throw new UnauthorizedException('Invalid or expired token');
    }
  }

  private extractToken(request: Record<string, unknown>): string | undefined {
    // Header Authorization: Bearer <token>
    const authHeader = (request.headers as Record<string, unknown>)?.authorization;
    if (typeof authHeader === 'string') {
      const [type, token] = authHeader.split(' ');
      if (type === 'Bearer' && token) return token;
    }

    // Cookie fallback
    const cookies = request.cookies as Record<string, unknown> | undefined;
    const cookieToken = cookies?.origami_token;
    if (typeof cookieToken === 'string') return cookieToken;

    // Query param fallback (para WebSocket upgrade)
    const query = request.query as Record<string, unknown> | undefined;
    const queryToken = query?.token;
    if (typeof queryToken === 'string') return queryToken;

    return undefined;
  }
}

/**
 * Roles Guard — verifica RBAC por role
 */
@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<string[]>(ROLES_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (!requiredRoles || requiredRoles.length === 0) return true;

    const request = context.switchToHttp().getRequest();
    const user = request.user as AuthenticatedUser | undefined;

    if (!user || !user.role) {
      throw new ForbiddenException('Access denied — no role assigned');
    }

    if (!requiredRoles.includes(user.role)) {
      throw new ForbiddenException(`Requires one of roles: ${requiredRoles.join(', ')}`);
    }

    return true;
  }
}

/**
 * Scopes Guard — verifica OAuth2 scopes
 */
@Injectable()
export class ScopesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredScopes = this.reflector.getAllAndOverride<string[]>(SCOPES_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (!requiredScopes || requiredScopes.length === 0) return true;

    const request = context.switchToHttp().getRequest();
    const user = request.user as AuthenticatedUser | undefined;

    if (!user || !user.scopes) {
      throw new ForbiddenException('Insufficient scope');
    }

    const hasAllScopes = requiredScopes.every((scope) => user.scopes.includes(scope));
    if (!hasAllScopes) {
      throw new ForbiddenException(`Requires scopes: ${requiredScopes.join(', ')}`);
    }

    return true;
  }
}
