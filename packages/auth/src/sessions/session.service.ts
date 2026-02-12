// ============================================================
// @origami/auth — Session Service (Redis-backed)
// ============================================================

import { Injectable, UnauthorizedException } from '@nestjs/common';
import { v4 as uuidv4 } from 'uuid';
import type Redis from 'ioredis';
import {
  REDIS_SESSION_PREFIX,
  REDIS_USER_SESSIONS_PREFIX,
  DEFAULT_SESSION_TTL,
} from '../constants.js';
import type { SessionData } from '../types.js';

export interface SessionServiceOptions {
  /** TTL da sessão em segundos */
  sessionTtl?: number;
  /** Máximo de sessões simultâneas por usuário */
  maxSessionsPerUser?: number;
  /** Prefixo customizado para chaves Redis */
  keyPrefix?: string;
}

@Injectable()
export class SessionService {
  private readonly sessionTtl: number;
  private readonly maxSessions: number;
  private readonly prefix: string;

  constructor(
    private readonly redis: Redis,
    private readonly options: SessionServiceOptions = {},
  ) {
    this.sessionTtl = options.sessionTtl ?? DEFAULT_SESSION_TTL;
    this.maxSessions = options.maxSessionsPerUser ?? 5;
    this.prefix = options.keyPrefix ?? REDIS_SESSION_PREFIX;
  }

  /** Cria uma nova sessão */
  async create(params: {
    userId: string;
    email: string;
    role: string;
    ip: string;
    userAgent: string;
    channel: string;
    refreshTokenHash: string;
    tenantId?: string;
    metadata?: Record<string, unknown>;
  }): Promise<SessionData> {
    const id = uuidv4();
    const now = new Date();
    const expiresAt = new Date(now.getTime() + this.sessionTtl * 1000);

    const session: SessionData = {
      id,
      userId: params.userId,
      email: params.email,
      role: params.role,
      ip: params.ip,
      userAgent: params.userAgent,
      channel: params.channel,
      refreshTokenHash: params.refreshTokenHash,
      tenantId: params.tenantId,
      createdAt: now.toISOString(),
      lastAccessAt: now.toISOString(),
      expiresAt: expiresAt.toISOString(),
      metadata: params.metadata,
    };

    const sessionKey = `${this.prefix}${id}`;
    const userSessionsKey = `${REDIS_USER_SESSIONS_PREFIX}${params.userId}`;

    const pipeline = this.redis.pipeline();

    // Salvar sessão
    pipeline.setex(sessionKey, this.sessionTtl, JSON.stringify(session));

    // Adicionar ao set de sessões do usuário
    pipeline.sadd(userSessionsKey, id);
    pipeline.expire(userSessionsKey, this.sessionTtl);

    await pipeline.exec();

    // Limpar sessões excedentes (FIFO)
    await this.enforceMaxSessions(params.userId);

    return session;
  }

  /** Busca uma sessão por ID */
  async findById(sessionId: string): Promise<SessionData | null> {
    const data = await this.redis.get(`${this.prefix}${sessionId}`);
    if (!data) return null;

    const session = JSON.parse(data) as SessionData;

    // Verificar expiração
    if (new Date(session.expiresAt) < new Date()) {
      await this.destroy(sessionId);
      return null;
    }

    return session;
  }

  /** Valida e retorna uma sessão (lança exceção se inválida) */
  async validate(sessionId: string): Promise<SessionData> {
    const session = await this.findById(sessionId);
    if (!session) {
      throw new UnauthorizedException('Session expired or invalid');
    }
    return session;
  }

  /** Atualiza o último acesso e estende TTL */
  async touch(sessionId: string): Promise<void> {
    const session = await this.findById(sessionId);
    if (!session) return;

    session.lastAccessAt = new Date().toISOString();
    session.expiresAt = new Date(
      Date.now() + this.sessionTtl * 1000,
    ).toISOString();

    const key = `${this.prefix}${sessionId}`;
    await this.redis.setex(key, this.sessionTtl, JSON.stringify(session));
  }

  /** Atualiza o hash do refresh token na sessão */
  async updateRefreshToken(
    sessionId: string,
    newRefreshTokenHash: string,
  ): Promise<void> {
    const session = await this.findById(sessionId);
    if (!session) return;

    session.refreshTokenHash = newRefreshTokenHash;
    session.lastAccessAt = new Date().toISOString();

    const key = `${this.prefix}${sessionId}`;
    const ttl = await this.redis.ttl(key);
    if (ttl > 0) {
      await this.redis.setex(key, ttl, JSON.stringify(session));
    }
  }

  /** Destrói uma sessão */
  async destroy(sessionId: string): Promise<void> {
    const session = await this.findById(sessionId);
    const key = `${this.prefix}${sessionId}`;

    const pipeline = this.redis.pipeline();
    pipeline.del(key);

    if (session) {
      const userSessionsKey = `${REDIS_USER_SESSIONS_PREFIX}${session.userId}`;
      pipeline.srem(userSessionsKey, sessionId);
    }

    await pipeline.exec();
  }

  /** Destrói todas as sessões de um usuário */
  async destroyAllForUser(userId: string): Promise<number> {
    const userSessionsKey = `${REDIS_USER_SESSIONS_PREFIX}${userId}`;
    const sessionIds = await this.redis.smembers(userSessionsKey);

    if (sessionIds.length === 0) return 0;

    const pipeline = this.redis.pipeline();
    for (const sid of sessionIds) {
      pipeline.del(`${this.prefix}${sid}`);
    }
    pipeline.del(userSessionsKey);
    await pipeline.exec();

    return sessionIds.length;
  }

  /** Lista todas as sessões ativas de um usuário */
  async listForUser(userId: string): Promise<SessionData[]> {
    const userSessionsKey = `${REDIS_USER_SESSIONS_PREFIX}${userId}`;
    const sessionIds = await this.redis.smembers(userSessionsKey);

    const sessions: SessionData[] = [];
    const expiredIds: string[] = [];

    for (const sid of sessionIds) {
      const session = await this.findById(sid);
      if (session) {
        sessions.push(session);
      } else {
        expiredIds.push(sid);
      }
    }

    // Limpar referências expiradas
    if (expiredIds.length > 0) {
      await this.redis.srem(userSessionsKey, ...expiredIds);
    }

    return sessions;
  }

  /** Conta sessões ativas de um usuário */
  async countForUser(userId: string): Promise<number> {
    const userSessionsKey = `${REDIS_USER_SESSIONS_PREFIX}${userId}`;
    return this.redis.scard(userSessionsKey);
  }

  /** Garante que o usuário não exceda o máximo de sessões simultâneas */
  private async enforceMaxSessions(userId: string): Promise<void> {
    const sessions = await this.listForUser(userId);
    if (sessions.length <= this.maxSessions) return;

    // Ordenar por lastAccessAt (mais antigas primeiro)
    sessions.sort(
      (a, b) =>
        new Date(a.lastAccessAt).getTime() -
        new Date(b.lastAccessAt).getTime(),
    );

    // Remover sessões mais antigas
    const toRemove = sessions.slice(0, sessions.length - this.maxSessions);
    for (const session of toRemove) {
      await this.destroy(session.id);
    }
  }
}
