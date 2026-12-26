import { type NextRequest, NextResponse } from 'next/server';
import {
  SESSION_COOKIE,
  allowLoginAttempt,
  checkLogin,
  clearLoginAttempts,
  createSession,
  isAdminConfigured,
  isSameSite,
  sessionCookieOptions,
} from '@/lib/adminAuth';

export const dynamic = 'force-dynamic';

const reply = (body: object, status: number) =>
  NextResponse.json(body, { status, headers: { 'Cache-Control': 'no-store' } });

export async function POST(request: NextRequest) {
  if (!isSameSite(request)) return reply({ error: 'Not allowed.' }, 403);
  if (!isAdminConfigured()) return reply({ error: 'Login is not set up yet.' }, 503);

  const body = await request.json().catch(() => null);
  const email = body?.email;
  const password = body?.password;
  if (typeof email !== 'string' || typeof password !== 'string' || email.length > 200 || password.length > 200) {
    return reply({ error: 'Enter your email and password.' }, 400);
  }

  try {
    if (!(await allowLoginAttempt(request))) {
      return reply({ error: 'Too many tries. Wait 15 minutes, then try again.' }, 429);
    }
    if (!(await checkLogin(email, password))) {
      return reply({ error: 'Wrong email or password.' }, 401);
    }
    await clearLoginAttempts(request);
  } catch (error) {
    console.error('Admin login error:', error);
    return reply({ error: 'Something went wrong. Try again in a minute.' }, 503);
  }

  const session = createSession();
  if (!session) return reply({ error: 'Login is not set up yet.' }, 503);
  const response = reply({ ok: true }, 200);
  response.cookies.set(SESSION_COOKIE, session.value, { ...sessionCookieOptions, maxAge: session.maxAge });
  return response;
}
