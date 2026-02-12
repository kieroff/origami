import type { FastifyRequest, FastifyReply } from 'fastify';
import type Redis from 'ioredis';
import type { PrismaClient } from '@prisma/client';
import { getCachedLink, cacheLink } from './cache.js';

function computeCacheTtl(expiresAt: Date | null): number {
  if (!expiresAt) return 86400; // 24h
  const remaining = Math.floor((expiresAt.getTime() - Date.now()) / 1000);
  return Math.max(remaining, 60);
}

export function createRedirectHandler(redis: Redis, prisma: PrismaClient) {
  return async function redirectHandler(
    request: FastifyRequest<{ Params: { slug: string } }>,
    reply: FastifyReply,
  ) {
    const { slug } = request.params;

    // 1. Try cache
    const cached = await getCachedLink(redis, slug);
    if (cached) {
      if (!cached.isActive) {
        return reply.code(404).send({ error: 'Link not found' });
      }
      if (cached.expiresAt && new Date(cached.expiresAt) < new Date()) {
        return reply.code(410).send({ error: 'Link expired' });
      }

      // Fire-and-forget hit counter
      redis.incr(`hits:${slug}`).catch(() => {});

      return reply.redirect(cached.targetUrl);
    }

    // 2. Fallback to database
    try {
      const link = await prisma.shortLink.findUnique({
        where: { slug },
        select: {
          targetUrl: true,
          expiresAt: true,
          isActive: true,
        },
      });

      if (!link || !link.isActive) {
        return reply.code(404).send({ error: 'Link not found' });
      }

      if (link.expiresAt && link.expiresAt < new Date()) {
        return reply.code(410).send({ error: 'Link expired' });
      }

      // 3. Cache for next requests
      const ttl = computeCacheTtl(link.expiresAt);
      await cacheLink(
        redis,
        slug,
        {
          targetUrl: link.targetUrl,
          expiresAt: link.expiresAt?.toISOString() ?? null,
          isActive: link.isActive,
        },
        ttl,
      );

      // 4. Increment hits
      prisma.shortLink
        .update({ where: { slug }, data: { hits: { increment: 1 } } })
        .catch(() => {});

      return reply.redirect(link.targetUrl);
    } catch (err) {
      request.log.error(err, 'Error resolving redirect');
      return reply.code(500).send({ error: 'Internal server error' });
    }
  };
}
