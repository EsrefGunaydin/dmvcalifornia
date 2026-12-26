import { type NextRequest, NextResponse } from 'next/server';
import { saveAdSettings } from '@/lib/adSettings';
import { isLoggedIn, isSameSite } from '@/lib/adminAuth';

export const dynamic = 'force-dynamic';

const reply = (body: object, status: number) =>
  NextResponse.json(body, { status, headers: { 'Cache-Control': 'no-store' } });

export async function PUT(request: NextRequest) {
  if (!isSameSite(request)) return reply({ error: 'Not allowed.' }, 403);
  if (!isLoggedIn(request)) return reply({ error: 'Your login has ended. Reload the page and log in again.' }, 401);

  const body = await request.json().catch(() => null);
  if (!body || typeof body !== 'object' || Array.isArray(body)) return reply({ error: 'Nothing to save.' }, 400);

  try {
    return reply(await saveAdSettings(body), 200);
  } catch (error) {
    console.error('Ad settings save error:', error);
    return reply({ error: 'Could not save. Your changes are not live. Try again in a minute.' }, 503);
  }
}
