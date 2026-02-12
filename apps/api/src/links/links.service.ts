import {
  Injectable,
  ConflictException,
  NotFoundException,
  Logger,
} from '@nestjs/common';
import { LinksRepository } from './links.repository';
import { RedisService } from '../redis/redis.service';
import type { ShortLink } from '@prisma/client';
import type {
  CreateLinkDto,
  UpdateLinkDto,
  ListLinksQuery,
} from './dto/link.schema';

/** Gera slug aleatório URL-safe */
function generateSlug(length = 7): string {
  const chars =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-';
  let slug = '';
  const bytes = new Uint8Array(length);
  crypto.getRandomValues(bytes);
  for (let i = 0; i < length; i++) {
    slug += chars[bytes[i] % chars.length];
  }
  return slug;
}

/** TTL em segundos baseado na expiração do link */
function computeCacheTtl(expiresAt: Date | null): number {
  if (!expiresAt) return 86400; // 24h default
  const remaining = Math.floor((expiresAt.getTime() - Date.now()) / 1000);
  return Math.max(remaining, 60); // mínimo 60s
}

/** Formato do cache Redis */
interface CachedLink {
  targetUrl: string;
  expiresAt: string | null;
  isActive: boolean;
}

@Injectable()
export class LinksService {
  private readonly logger = new Logger(LinksService.name);

  constructor(
    private readonly repo: LinksRepository,
    private readonly redis: RedisService,
  ) {}

  // ─── Create ─────────────────────────────────────────────
  async create(dto: CreateLinkDto): Promise<ShortLink> {
    let slug = dto.slug;

    if (slug) {
      const exists = await this.repo.slugExists(slug);
      if (exists) {
        throw new ConflictException(`Slug "${slug}" is already in use`);
      }
    } else {
      // Gerar slug único
      let attempts = 0;
      do {
        slug = generateSlug();
        attempts++;
        if (attempts > 10) {
          throw new ConflictException('Unable to generate unique slug');
        }
      } while (await this.repo.slugExists(slug));
    }

    const link = await this.repo.create({
      slug,
      targetUrl: dto.targetUrl,
      expiresAt: dto.expiresAt ? new Date(dto.expiresAt) : null,
    });

    // Cache para redirect
    await this.cacheLink(link);

    this.logger.log(`Link created: ${slug} → ${dto.targetUrl}`);
    return link;
  }

  // ─── Find by ID ─────────────────────────────────────────
  async findById(id: string): Promise<ShortLink> {
    const link = await this.repo.findById(id);
    if (!link) {
      throw new NotFoundException(`Link with id "${id}" not found`);
    }
    return link;
  }

  // ─── List ───────────────────────────────────────────────
  async list(query: ListLinksQuery) {
    const { page, limit, active } = query;
    const skip = (page - 1) * limit;

    const where = active !== undefined ? { isActive: active } : {};

    const { data, total } = await this.repo.findMany({
      skip,
      take: limit,
      where,
    });

    return {
      data,
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  // ─── Update ─────────────────────────────────────────────
  async update(id: string, dto: UpdateLinkDto): Promise<ShortLink> {
    const existing = await this.findById(id);

    const link = await this.repo.update(id, {
      targetUrl: dto.targetUrl,
      isActive: dto.isActive,
      expiresAt:
        dto.expiresAt !== undefined
          ? dto.expiresAt
            ? new Date(dto.expiresAt)
            : null
          : undefined,
    });

    // Invalidar e re-cachear
    await this.invalidateCache(existing.slug);
    if (link.isActive) {
      await this.cacheLink(link);
    }

    this.logger.log(`Link updated: ${link.slug}`);
    return link;
  }

  // ─── Delete (soft) ──────────────────────────────────────
  async deactivate(id: string): Promise<ShortLink> {
    const existing = await this.findById(id);
    const link = await this.repo.delete(id);

    await this.invalidateCache(existing.slug);

    this.logger.log(`Link deactivated: ${link.slug}`);
    return link;
  }

  // ─── Resolve (para redirect service) ────────────────────
  async resolve(slug: string): Promise<{ targetUrl: string } | null> {
    // 1. Tentar cache
    const cached = await this.redis.get(`link:${slug}`);
    if (cached) {
      const data = JSON.parse(cached) as CachedLink;
      if (!data.isActive) return null;
      if (data.expiresAt && new Date(data.expiresAt) < new Date()) return null;

      // Incrementar hits fire-and-forget
      this.redis
        .getClient()
        .incr(`hits:${slug}`)
        .catch(() => {});
      return { targetUrl: data.targetUrl };
    }

    // 2. Fallback DB
    const link = await this.repo.findBySlug(slug);
    if (!link || !link.isActive) return null;
    if (link.expiresAt && link.expiresAt < new Date()) return null;

    // 3. Cachear para próximos requests
    await this.cacheLink(link);

    // 4. Incrementar hits
    this.repo.incrementHits(slug).catch(() => {});

    return { targetUrl: link.targetUrl };
  }

  // ─── Cache helpers ──────────────────────────────────────
  private async cacheLink(link: ShortLink): Promise<void> {
    const cached: CachedLink = {
      targetUrl: link.targetUrl,
      expiresAt: link.expiresAt?.toISOString() ?? null,
      isActive: link.isActive,
    };
    const ttl = computeCacheTtl(link.expiresAt);
    await this.redis.set(`link:${link.slug}`, JSON.stringify(cached), ttl);
  }

  private async invalidateCache(slug: string): Promise<void> {
    await this.redis.del(`link:${slug}`);
  }
}
