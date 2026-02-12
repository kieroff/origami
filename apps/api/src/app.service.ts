import { Injectable } from '@nestjs/common';
import { PrismaService } from './prisma/prisma.service';
import { RedisService } from './redis/redis.service';

@Injectable()
export class AppService {
  constructor(
    private prisma: PrismaService,
    private redis: RedisService,
  ) {}

  getHello(): string {
    return 'Origami API is running! 🚀';
  }

  async getHealth() {
    const startTime = Date.now();
    const health: Record<string, any> = {
      status: 'ok',
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      version: process.env.npm_package_version ?? '0.0.1',
      services: {
        database: { status: 'unknown', latency: 0 },
        redis: { status: 'unknown', latency: 0 },
      },
    };

    // Test database
    try {
      const dbStart = Date.now();
      await this.prisma.$queryRaw`SELECT 1`;
      health.services.database = {
        status: 'connected',
        latency: Date.now() - dbStart,
      };
    } catch {
      health.services.database = { status: 'disconnected', latency: 0 };
      health.status = 'degraded';
    }

    // Test Redis
    try {
      const redisStart = Date.now();
      await this.redis.set('health:check', 'ok', 10);
      const value = await this.redis.get('health:check');
      health.services.redis = {
        status: value === 'ok' ? 'connected' : 'error',
        latency: Date.now() - redisStart,
      };
    } catch {
      health.services.redis = { status: 'disconnected', latency: 0 };
      health.status = 'degraded';
    }

    health.responseTime = Date.now() - startTime;
    return health;
  }
}
