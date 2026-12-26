import { NextResponse } from 'next/server';
import { readAdSettings } from '@/lib/adSettings';

export const dynamic = 'force-dynamic';

// Read by the iPhone app when it opens. Public: it holds nothing private.
export async function GET() {
  try {
    const { ads } = await readAdSettings();
    return NextResponse.json({ ads }, { headers: { 'Cache-Control': 'public, max-age=0, s-maxage=60' } });
  } catch (error) {
    console.error('app-config error:', error);
    // An error, not the defaults: the app then keeps the last settings it got.
    return NextResponse.json({ error: 'Settings unavailable' }, { status: 503, headers: { 'Cache-Control': 'no-store' } });
  }
}
