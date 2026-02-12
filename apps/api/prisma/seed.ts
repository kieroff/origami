import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding database...');

  // Seed admin user
  const hashedPassword = await bcrypt.hash('admin123', 10);
  const admin = await prisma.user.upsert({
    where: { email: 'admin@origami.dev' },
    update: {},
    create: {
      email: 'admin@origami.dev',
      password: hashedPassword,
      username: 'admin',
      role: 'ADMIN',
      first_name: 'Admin',
      last_name: 'Origami',
      created_by: 'seed',
      updated_by: 'seed',
    },
  });

  const links = await Promise.all([
    prisma.shortLink.upsert({
      where: { slug: 'origami' },
      update: {},
      create: {
        slug: 'origami',
        targetUrl: 'https://github.com/ESKieroff/origami',
        isActive: true,
      },
    }),
    prisma.shortLink.upsert({
      where: { slug: 'docs' },
      update: {},
      create: {
        slug: 'docs',
        targetUrl: 'https://github.com/ESKieroff/origami#readme',
        isActive: true,
      },
    }),
    prisma.shortLink.upsert({
      where: { slug: 'expired' },
      update: {},
      create: {
        slug: 'expired',
        targetUrl: 'https://example.com/expired',
        isActive: true,
        expiresAt: new Date('2025-01-01'),
      },
    }),
  ]);

  console.log(`✅ Seed completed: 1 admin user, ${links.length} links created`);
  console.log(`   Admin: ${admin.email}`);
}

main()
  .catch((e) => {
    console.error('❌ Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
