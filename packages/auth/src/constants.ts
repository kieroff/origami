// ============================================================
// @origami/auth — Constants
// ============================================================

/** Metadata keys para decorators */
export const IS_PUBLIC_KEY = 'origami:isPublic';
export const ROLES_KEY = 'origami:roles';
export const SCOPES_KEY = 'origami:scopes';
export const PERMISSIONS_KEY = 'origami:permissions';

/** Redis key prefixes */
export const REDIS_SESSION_PREFIX = 'session:';
export const REDIS_TOKEN_BLACKLIST_PREFIX = 'token:blacklist:';
export const REDIS_REFRESH_TOKEN_PREFIX = 'token:refresh:';
export const REDIS_USER_SESSIONS_PREFIX = 'user:sessions:';
export const REDIS_RATE_LIMIT_PREFIX = 'ratelimit:auth:';
export const REDIS_OAUTH2_CODE_PREFIX = 'oauth2:code:';

/** TTLs padrão (em segundos) */
export const DEFAULT_ACCESS_TOKEN_TTL = 900; // 15 minutos
export const DEFAULT_REFRESH_TOKEN_TTL = 604800; // 7 dias
export const DEFAULT_SESSION_TTL = 86400; // 24 horas
export const DEFAULT_AUTH_CODE_TTL = 300; // 5 minutos
export const MAX_LOGIN_ATTEMPTS = 5;
export const LOGIN_LOCKOUT_TTL = 900; // 15 min lockout

/** OAuth2 scopes disponíveis */
export const OAUTH2_SCOPES = {
  OPENID: 'openid',
  PROFILE: 'profile',
  EMAIL: 'email',
  OFFLINE_ACCESS: 'offline_access',
  // ERP-specific scopes
  ERP_READ: 'erp:read',
  ERP_WRITE: 'erp:write',
  ERP_ADMIN: 'erp:admin',
  PDV_READ: 'pdv:read',
  PDV_WRITE: 'pdv:write',
  REPORTS_READ: 'reports:read',
  INVENTORY_READ: 'inventory:read',
  INVENTORY_WRITE: 'inventory:write',
  FINANCE_READ: 'finance:read',
  FINANCE_WRITE: 'finance:write',
} as const;

/** Channels/audiences válidos */
export const CHANNELS = {
  WEB: 'origami-web',
  PDV: 'origami-pdv',
  MOBILE: 'origami-mobile',
  API: 'origami-api',
} as const;

/** Issuer do auth server */
export const AUTH_ISSUER = 'origami-auth';

/** Algoritmo JWT */
export const JWT_ALGORITHM = 'RS256';
