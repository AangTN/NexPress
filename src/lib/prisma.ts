import { PrismaClient } from '@prisma/client';

const globalForPrisma = globalThis as unknown as { prisma: PrismaClient | undefined };

export const prisma =
  globalForPrisma.prisma ||
  new PrismaClient({
    log: ['query', 'info', 'warn', 'error'],
    // Thêm dòng này để thỏa mãn yêu cầu của Prisma Accelerate client
    // @ts-ignore: Trong trường hợp type vẫn báo lỗi dù đã truyền vào
    accelerateUrl: process.env.DATABASE_URL, 
  });

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;

export default prisma;