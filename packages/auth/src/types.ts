// ============================================================
// @origami/auth — Types
// ============================================================

/** JWT token payload — usado em access e refresh tokens */
export interface JwtPayload {
  /** Subject — user ID (UUID) */
  sub: string;
  /** User email */
  email: string;
  /** Role do usuário (RBAC) */
  role: string;
  /** Client/channel que originou o token */
  aud: string;
  /** Issuer — auth server identifier */
  iss: string;
  /** Token ID para revogação individual */
  jti: string;
  /** Session ID vinculada a este token */
  sid: string;
  /** Tenant ID (multi-tenancy) */
  tid?: string;
  /** Scopes OAuth2 concedidos */
  scopes?: string[];
  /** Issued at (epoch) */
  iat?: number;
  /** Expiration (epoch) */
  exp?: number;
}

/** Dados de sessão armazenados no Redis */
export interface SessionData {
  /** Session ID */
  id: string;
  /** User ID */
  userId: string;
  /** User email */
  email: string;
  /** User role */
  role: string;
  /** IP de origem */
  ip: string;
  /** User-Agent */
  userAgent: string;
  /** Canal (web, pdv, mobile, api) */
  channel: string;
  /** Tenant ID */
  tenantId?: string;
  /** Refresh token hash (para revogação) */
  refreshTokenHash: string;
  /** Data de criação (ISO) */
  createdAt: string;
  /** Data de último acesso (ISO) */
  lastAccessAt: string;
  /** Data de expiração (ISO) */
  expiresAt: string;
  /** Metadados adicionais */
  metadata?: Record<string, unknown>;
}

/** Tokens retornados ao cliente */
export interface TokenResponse {
  access_token: string;
  refresh_token: string;
  id_token?: string;
  token_type: 'Bearer';
  expires_in: number;
  refresh_expires_in: number;
  scope: string;
  session_id: string;
}

/** Request OAuth2 para token endpoint */
export interface OAuth2TokenRequest {
  grant_type: 'authorization_code' | 'refresh_token' | 'client_credentials' | 'password';
  code?: string;
  redirect_uri?: string;
  client_id: string;
  client_secret?: string;
  refresh_token?: string;
  username?: string;
  password?: string;
  scope?: string;
}

/** Dados de cliente OAuth2 */
export interface OAuth2Client {
  id: string;
  clientId: string;
  clientSecret: string;
  name: string;
  redirectUris: string[];
  allowedScopes: string[];
  allowedGrantTypes: string[];
  accessTokenTtl: number;
  refreshTokenTtl: number;
  active: boolean;
}

/** Request de introspection (RFC 7662) */
export interface IntrospectionRequest {
  token: string;
  token_type_hint?: 'access_token' | 'refresh_token';
}

/** Response de introspection */
export interface IntrospectionResponse {
  active: boolean;
  scope?: string;
  client_id?: string;
  username?: string;
  token_type?: string;
  exp?: number;
  iat?: number;
  sub?: string;
  aud?: string;
  iss?: string;
  jti?: string;
  sid?: string;
}

/** Dados do usuário autenticado (injetado no request) */
export interface AuthenticatedUser {
  id: string;
  email: string;
  role: string;
  sessionId: string;
  channel: string;
  tenantId?: string;
  scopes: string[];
}
