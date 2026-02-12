import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import type { Prisma, ShortLink } from '@prisma/client';

@Injectable()
export class LinksRepository {
  constructor(private readonly prisma: PrismaService) {}

  async create(data: Prisma.ShortLinkCreateInput): Promise<ShortLink> {
    return this.prisma.shortLink.create({ data });
  }

  async findById(id: string): Promise<ShortLink | null> {
    return this.prisma.shortLink.findUnique({ where: { id } });
  }

  async findBySlug(slug: string): Promise<ShortLink | null> {
    return this.prisma.shortLink.findUnique({ where: { slug } });
  }

  async findMany(params: {
    skip: number;
    take: number;
    where?: Prisma.ShortLinkWhereInput;
    orderBy?: Prisma.ShortLinkOrderByWithRelationInput;
  }): Promise<{ data: ShortLink[]; total: number }> {
    const [data, total] = await this.prisma.$transaction([
      this.prisma.shortLink.findMany({
        skip: params.skip,
        take: params.take,
        where: params.where,
        orderBy: params.orderBy ?? { createdAt: 'desc' },
      }),
      this.prisma.shortLink.count({ where: params.where }),
    ]);

    return { data, total };
  }

  async update(
    id: string,
    data: Prisma.ShortLinkUpdateInput,
  ): Promise<ShortLink> {
    return this.prisma.shortLink.update({ where: { id }, data });
  }

  async delete(id: string): Promise<ShortLink> {
    return this.prisma.shortLink.update({
      where: { id },
      data: { isActive: false },
    });
  }

  async incrementHits(slug: string): Promise<void> {
    await this.prisma.shortLink.update({
      where: { slug },
      data: { hits: { increment: 1 } },
    });
  }

  async slugExists(slug: string): Promise<boolean> {
    const count = await this.prisma.shortLink.count({ where: { slug } });
    return count > 0;
  }
}
