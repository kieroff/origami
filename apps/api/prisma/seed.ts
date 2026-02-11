import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding database...');

  // Example: Create a test user
  const user = await prisma.user.upsert({
    where: { email: 'admin@origami.dev' },
    update: {},
    create: {
      email: 'admin@origami.dev',
      name: 'Admin User',
      password: 'hashed_password_here', // Remember to hash in production!
    },
  });

  console.log('✅ Seed completed:', user);
}

main()
  .catch((e) => {
    console.error('❌ Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
