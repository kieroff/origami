import Fastify from 'fastify';
import { PrismaClient } from '@prisma/client';
import { createRedisClient } from './cache.js';
import { createRedirectHandler } from './redirect.handler.js';
import { createHealthHandler } from './health.js';

const PORT = Number(process.env.PORT ?? 3002);
const HOST = process.env.HOST ?? '0.0.0.0';

async function main() {
  const fastify = Fastify({
    logger: {
      level: process.env.LOG_LEVEL ?? 'info',
      ...(process.env.NODE_ENV !== 'production' && {
        transport: { target: 'pino-pretty', options: { colorize: true } },
      }),
    },
  });

  // ─── Dependencies ─────────────────────────────────────────
  const redis = createRedisClient();
  const prisma = new PrismaClient();

  await prisma.$connect();
  fastify.log.info('Database connected');

  redis.on('connect', () => fastify.log.info('Redis connected'));
  redis.on('error', (err) => fastify.log.error(err, 'Redis error'));

  // ─── Routes ───────────────────────────────────────────────
  fastify.get('/health', createHealthHandler(redis, prisma));
  fastify.get<{ Params: { slug: string } }>(
    '/:slug',
    createRedirectHandler(redis, prisma),
  );

  // ─── Graceful shutdown ────────────────────────────────────
  const shutdown = async () => {
    fastify.log.info('Shutting down...');
    await fastify.close();
    await redis.quit();
    await prisma.$disconnect();
    process.exit(0);
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);

  // ─── Start ────────────────────────────────────────────────
  await fastify.listen({ port: PORT, host: HOST });
  fastify.log.info(`Redirect service listening on ${HOST}:${PORT}`);
}

main().catch((err) => {
  console.error('Failed to start redirect service:', err);
  process.exit(1);
});
