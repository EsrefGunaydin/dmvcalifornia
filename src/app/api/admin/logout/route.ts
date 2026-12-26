import { type NextRequest, NextResponse } from 'next/server';
import { SESSION_COOKIE, isSameSite, sessionCookieOptions } from '@/lib/adminAuth';

export const dynamic = 'force-dynamic';

export async function POST(request: NextRequest) {
  if (!isSameSite(request)) return NextResponse.json({ error: 'Not allowed.' }, { status: 403 });
  const response = NextResponse.json({ ok: true }, { headers: { 'Cache-Control': 'no-store' } });
  response.cookies.set(SESSION_COOKIE, '', { ...sessionCookieOptions, maxAge: 0 });
  return response;
}
