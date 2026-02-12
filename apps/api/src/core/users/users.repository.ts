import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { User, Prisma } from '@prisma/client';

@Injectable()
export class UsersRepository {
  constructor(private prisma: PrismaService) {}

  async create(data: Prisma.UserCreateInput): Promise<User> {
    return this.prisma.user.create({ data });
  }

  async findAll(orderBy: string): Promise<User[]> {
    return this.prisma.user.findMany({
      where: { active: true },
      orderBy: { [orderBy]: 'asc' },
    });
  }

  async findById(id: string): Promise<User | null> {
    return this.prisma.user.findUnique({ where: { id } });
  }

  async findByEmail(email: string): Promise<User | null> {
    return this.prisma.user.findUnique({ where: { email } });
  }

  async findManyByIds(ids: string[]): Promise<User[]> {
    return this.prisma.user.findMany({
      where: { id: { in: ids } },
    });
  }

  async matchUserByData(email: string, username: string): Promise<User[]> {
    return this.prisma.user.findMany({
      where: {
        OR: [
          { email: { equals: email, mode: 'insensitive' } },
          { username: { equals: username, mode: 'insensitive' } },
        ],
      },
    });
  }

  async userAlreadyExists(email: string, username: string): Promise<boolean> {
    const users = await this.prisma.user.findMany({
      where: {
        OR: [{ email: { equals: email } }, { username: { equals: username } }],
      },
    });
    return users.length > 0;
  }

  async update(id: string, data: Prisma.UserUpdateInput): Promise<User> {
    return this.prisma.user.update({ where: { id }, data });
  }

  async delete(
    id: string,
    softDelete: boolean,
    currentUser: string,
  ): Promise<void> {
    if (softDelete) {
      await this.prisma.user.update({
        where: { id },
        data: {
          active: false,
          updated_at: new Date(),
          updated_by: currentUser,
        },
      });
    } else {
      await this.prisma.user.delete({ where: { id } });
    }
  }

  async reactivate(id: string): Promise<void> {
    if (!id) {
      throw new Error('ID not found');
    }
    const existingUser = await this.findById(id);
    if (!existingUser) {
      throw new Error('User not found');
    }

    await this.prisma.user.update({
      where: { id },
      data: {
        active: true,
        updated_at: new Date(),
      },
    });
  }
}
