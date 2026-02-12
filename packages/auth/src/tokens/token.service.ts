// ============================================================
// @origami/auth — Token Service (RS256 JWT + revogação)
// ============================================================

import { Injectable } from "@nestjs/common";
import { createHash, generateKeyPairSync } from "node:crypto";
import {
  SignJWT,
  jwtVerify,
  importPKCS8,
  importSPKI,
  exportJWK,
  type JWK,
} from "jose";
import { v4 as uuidv4 } from "uuid";
import type Redis from "ioredis";
import {
  REDIS_TOKEN_BLACKLIST_PREFIX,
  DEFAULT_ACCESS_TOKEN_TTL,
  DEFAULT_REFRESH_TOKEN_TTL,
  AUTH_ISSUER,
  JWT_ALGORITHM,
} from "../constants.js";
import type { JwtPayload, TokenResponse } from "../types.js";

export interface TokenServiceOptions {
  /** PEM da chave privada RS256 */
  privateKeyPem: string;
  /** PEM da chave pública RS256 */
  publicKeyPem: string;
  /** Key ID para JWKS */
  keyId?: string;
  /** TTL do access token em segundos */
  accessTokenTtl?: number;
  /** TTL do refresh token em segundos */
  refreshTokenTtl?: number;
  /** Issuer personalizado */
  issuer?: string;
}

@Injectable()
export class TokenService {
  private readonly accessTtl: number;
  private readonly refreshTtl: number;
  private readonly issuer: string;
  private readonly keyId: string;
  private privateKeyPem: string;
  private publicKeyPem: string;

  constructor(
    private readonly redis: Redis,
    private readonly options: TokenServiceOptions,
  ) {
    this.privateKeyPem = options.privateKeyPem;
    this.publicKeyPem = options.publicKeyPem;
    this.keyId = options.keyId ?? "origami-key-1";
    this.accessTtl = options.accessTokenTtl ?? DEFAULT_ACCESS_TOKEN_TTL;
    this.refreshTtl = options.refreshTokenTtl ?? DEFAULT_REFRESH_TOKEN_TTL;
    this.issuer = options.issuer ?? AUTH_ISSUER;
  }

  /** Gera um par de access + refresh tokens */
  async generateTokenPair(params: {
    userId: string;
    email: string;
    role: string;
    sessionId: string;
    audience: string;
    scopes?: string[];
    tenantId?: string;
  }): Promise<TokenResponse> {
    const accessJti = uuidv4();
    const refreshJti = uuidv4();
    const now = Math.floor(Date.now() / 1000);

    const privateKey = await importPKCS8(this.privateKeyPem, JWT_ALGORITHM);

    // Access Token
    const accessToken = await new SignJWT({
      email: params.email,
      role: params.role,
      sid: params.sessionId,
      tid: params.tenantId,
      scopes: params.scopes ?? [],
    } as Record<string, unknown>)
      .setProtectedHeader({
        alg: JWT_ALGORITHM,
        kid: this.keyId,
        typ: "at+jwt",
      })
      .setSubject(params.userId)
      .setIssuer(this.issuer)
      .setAudience(params.audience)
      .setJti(accessJti)
      .setIssuedAt(now)
      .setExpirationTime(now + this.accessTtl)
      .sign(privateKey);

    // Refresh Token
    const refreshToken = await new SignJWT({
      email: params.email,
      sid: params.sessionId,
      tid: params.tenantId,
    } as Record<string, unknown>)
      .setProtectedHeader({
        alg: JWT_ALGORITHM,
        kid: this.keyId,
        typ: "rt+jwt",
      })
      .setSubject(params.userId)
      .setIssuer(this.issuer)
      .setAudience(params.audience)
      .setJti(refreshJti)
      .setIssuedAt(now)
      .setExpirationTime(now + this.refreshTtl)
      .sign(privateKey);

    return {
      access_token: accessToken,
      refresh_token: refreshToken,
      token_type: "Bearer",
      expires_in: this.accessTtl,
      refresh_expires_in: this.refreshTtl,
      scope: (params.scopes ?? []).join(" "),
      session_id: params.sessionId,
    };
  }

  /** Verifica e decodifica um token */
  async verify(token: string, expectedAudience?: string): Promise<JwtPayload> {
    const publicKey = await importSPKI(this.publicKeyPem, JWT_ALGORITHM);

    const options: Parameters<typeof jwtVerify>[2] = {
      issuer: this.issuer,
      algorithms: [JWT_ALGORITHM],
    };

    if (expectedAudience) {
      options.audience = expectedAudience;
    }

    const { payload } = await jwtVerify(token, publicKey, options);

    // Verificar revogação
    const jti = payload.jti;
    if (jti) {
      const isRevoked = await this.isRevoked(jti);
      if (isRevoked) {
        throw new Error("Token has been revoked");
      }
    }

    return {
      sub: payload.sub as string,
      email: (payload as Record<string, unknown>).email as string,
      role: (payload as Record<string, unknown>).role as string,
      aud:
        (typeof payload.aud === "string"
          ? payload.aud
          : (payload.aud as string[])?.[0]) ?? "",
      iss: payload.iss as string,
      jti: payload.jti as string,
      sid: (payload as Record<string, unknown>).sid as string,
      tid: (payload as Record<string, unknown>).tid as string | undefined,
      scopes: ((payload as Record<string, unknown>).scopes as string[]) ?? [],
      iat: payload.iat,
      exp: payload.exp,
    };
  }

  /** Revoga um token pelo jti */
  async revoke(jti: string, expiresInSeconds: number): Promise<void> {
    const key = `${REDIS_TOKEN_BLACKLIST_PREFIX}${jti}`;
    await this.redis.setex(key, expiresInSeconds, "1");
  }

  /** Verifica se um token foi revogado */
  async isRevoked(jti: string): Promise<boolean> {
    const key = `${REDIS_TOKEN_BLACKLIST_PREFIX}${jti}`;
    const exists = await this.redis.exists(key);
    return exists === 1;
  }

  /** Hash de refresh token para armazenar na sessão */
  hashToken(token: string): string {
    return createHash("sha256").update(token).digest("hex");
  }

  /** Exporta a chave pública em formato JWKS */
  async getJwks(): Promise<{ keys: JWK[] }> {
    const publicKey = await importSPKI(this.publicKeyPem, JWT_ALGORITHM);
    const jwk = await exportJWK(publicKey);

    return {
      keys: [
        {
          ...jwk,
          kid: this.keyId,
          alg: JWT_ALGORITHM,
          use: "sig",
        },
      ],
    };
  }

  /** Gera um par de chaves RS256 (para setup inicial) */
  static generateKeyPair(): { privateKey: string; publicKey: string } {
    const { privateKey, publicKey } = generateKeyPairSync("rsa", {
      modulusLength: 2048,
      publicKeyEncoding: { type: "spki", format: "pem" },
      privateKeyEncoding: { type: "pkcs8", format: "pem" },
    });
    return { privateKey, publicKey };
  }
}
