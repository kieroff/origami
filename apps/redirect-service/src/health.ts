import type { FastifyRequest, FastifyReply } from 'fastify';
import type Redis from 'ioredis';
import type { PrismaClient } from '@prisma/client';

export function createHealthHandler(redis: Redis, prisma: PrismaClient) {
  return async function healthHandler(
    _request: FastifyRequest,
    reply: FastifyReply,
  ) {
    const health: Record<string, unknown> = {
      status: 'ok',
      service: 'redirect-service',
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      checks: {},
    };

    // Redis check
    try {
      const start = Date.now();
      await redis.ping();
      (health.checks as Record<string, unknown>).redis = {
        status: 'connected',
        latency: Date.now() - start,
      };
    } catch {
      (health.checks as Record<string, unknown>).redis = { status: 'disconnected' };
      health.status = 'degraded';
    }

    // Database check
    try {
      const start = Date.now();
      await prisma.$queryRaw`SELECT 1`;
      (health.checks as Record<string, unknown>).database = {
        status: 'connected',
        latency: Date.now() - start,
      };
    } catch {
      (health.checks as Record<string, unknown>).database = { status: 'disconnected' };
      health.status = 'degraded';
    }

    const statusCode = health.status === 'ok' ? 200 : 503;
    return reply.code(statusCode).send(health);
  };
}
