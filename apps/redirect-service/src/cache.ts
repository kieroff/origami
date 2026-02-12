import Redis from 'ioredis';

export interface CachedLink {
  targetUrl: string;
  expiresAt: string | null;
  isActive: boolean;
}

export function createRedisClient(): Redis {
  const client = new Redis({
    host: process.env.REDIS_HOST ?? 'localhost',
    port: Number(process.env.REDIS_PORT ?? 6379),
    password: process.env.REDIS_PASSWORD,
    retryStrategy: (times) => Math.min(times * 50, 2000),
    maxRetriesPerRequest: 3,
  });

  return client;
}

export async function getCachedLink(
  redis: Redis,
  slug: string,
): Promise<CachedLink | null> {
  const data = await redis.get(`link:${slug}`);
  if (!data) return null;
  return JSON.parse(data) as CachedLink;
}

export async function cacheLink(
  redis: Redis,
  slug: string,
  link: CachedLink,
  ttlSeconds: number,
): Promise<void> {
  await redis.setex(`link:${slug}`, ttlSeconds, JSON.stringify(link));
}
