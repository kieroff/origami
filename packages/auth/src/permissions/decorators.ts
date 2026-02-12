// ============================================================
// @origami/auth — Decorators
// ============================================================

import { SetMetadata, createParamDecorator, ExecutionContext } from '@nestjs/common';
import {
  IS_PUBLIC_KEY,
  ROLES_KEY,
  SCOPES_KEY,
  PERMISSIONS_KEY,
} from '../constants.js';
import type { AuthenticatedUser } from '../types.js';

/** Marca rota como pública (sem JWT) */
export const Public = () => SetMetadata(IS_PUBLIC_KEY, true);

/** Requer uma ou mais roles */
export const Roles = (...roles: string[]) => SetMetadata(ROLES_KEY, roles);

/** Requer um ou mais OAuth2 scopes */
export const Scopes = (...scopes: string[]) => SetMetadata(SCOPES_KEY, scopes);

/** Requer permissões granulares */
export const Permissions = (...permissions: string[]) =>
  SetMetadata(PERMISSIONS_KEY, permissions);

/** Extrai o usuário autenticado do request */
export const CurrentUser = createParamDecorator(
  (data: keyof AuthenticatedUser | undefined, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest();
    const user = request.user as AuthenticatedUser;

    if (!user) return null;
    if (data) return user[data];
    return user;
  },
);

/** Extrai o session ID do request */
export const SessionId = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext): string | undefined => {
    const request = ctx.switchToHttp().getRequest();
    return (request.user as AuthenticatedUser)?.sessionId;
  },
);

/** Extrai o channel/audience do request */
export const Channel = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext): string | undefined => {
    const request = ctx.switchToHttp().getRequest();
    return (
      (request.user as AuthenticatedUser)?.channel ??
      request.headers['x-origami-channel']
    );
  },
);
