// ============================================================
// @origami/auth — Main barrel export
// ============================================================

// Types
export type {
  JwtPayload,
  SessionData,
  TokenResponse,
  OAuth2TokenRequest,
  OAuth2Client,
  IntrospectionRequest,
  IntrospectionResponse,
  AuthenticatedUser,
} from './types.js';

// Constants
export {
  IS_PUBLIC_KEY,
  ROLES_KEY,
  SCOPES_KEY,
  PERMISSIONS_KEY,
  REDIS_SESSION_PREFIX,
  REDIS_TOKEN_BLACKLIST_PREFIX,
  REDIS_REFRESH_TOKEN_PREFIX,
  REDIS_USER_SESSIONS_PREFIX,
  REDIS_RATE_LIMIT_PREFIX,
  REDIS_OAUTH2_CODE_PREFIX,
  DEFAULT_ACCESS_TOKEN_TTL,
  DEFAULT_REFRESH_TOKEN_TTL,
  DEFAULT_SESSION_TTL,
  DEFAULT_AUTH_CODE_TTL,
  MAX_LOGIN_ATTEMPTS,
  LOGIN_LOCKOUT_TTL,
  OAUTH2_SCOPES,
  CHANNELS,
  AUTH_ISSUER,
  JWT_ALGORITHM,
} from './constants.js';

// Guards
export { JwtAuthGuard, RolesGuard, ScopesGuard } from './guards/index.js';

// Tokens
export { TokenService } from './tokens/index.js';
export type { TokenServiceOptions } from './tokens/index.js';

// Sessions
export { SessionService } from './sessions/index.js';
export type { SessionServiceOptions } from './sessions/index.js';

// Decorators
export {
  Public,
  Roles,
  Scopes,
  Permissions,
  CurrentUser,
  SessionId,
  Channel,
} from './permissions/index.js';
