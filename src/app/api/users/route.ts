import { NextResponse } from 'next/server';
import prisma from '@/lib/prisma';

export async function GET() {
  try {
    const users = await prisma.users.findMany({
      select: {
        id: true,
        email: true,
        full_name: true,
        avatar_url: true,
        role: true,
        is_active: true,
        created_at: true,
      },
      orderBy: { created_at: 'desc' },
      take: 100,
    });

    return NextResponse.json(users);
  } catch (error) {
    // log on server
    // eslint-disable-next-line no-console
    console.error('GET /api/users error', error);
    return new NextResponse('Internal Server Error', { status: 500 });
  }
}

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const { email, full_name } = body;
    if (!email) return new NextResponse('Missing email', { status: 400 });

    const created = await prisma.users.create({
      data: {
        email,
        full_name: full_name ?? null,
      },
      select: {
        id: true,
        email: true,
        full_name: true,
        created_at: true,
      },
    });

    return NextResponse.json(created, { status: 201 });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error('POST /api/users error', error);
    return new NextResponse('Internal Server Error', { status: 500 });
  }
}
