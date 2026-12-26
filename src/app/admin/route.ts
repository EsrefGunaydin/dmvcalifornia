import { randomBytes } from 'crypto';
import { type NextRequest, NextResponse } from 'next/server';
import { readAdSettings } from '@/lib/adSettings';
import { isAdminConfigured, isLoggedIn } from '@/lib/adminAuth';
import { adminPageHtml } from '@/lib/adminPageHtml';

export const dynamic = 'force-dynamic';

// A plain HTML response instead of a page.tsx on purpose: the site's layout
// loads ads and analytics, and neither belongs on a login page.
export async function GET(request: NextRequest) {
  const nonce = randomBytes(16).toString('base64');
  let html: string;
  if (!isLoggedIn(request)) {
    html = adminPageHtml({ nonce, view: 'login', configured: isAdminConfigured() });
  } else {
    try {
      const { ads, updatedAt } = await readAdSettings();
      html = adminPageHtml({ nonce, view: 'settings', ads, updatedAt: updatedAt?.toISOString() ?? null });
    } catch (error) {
      console.error('Admin page error:', error);
      html = adminPageHtml({ nonce, view: 'error' });
    }
  }
  return new NextResponse(html, {
    headers: {
      'Content-Type': 'text/html; charset=utf-8',
      'Cache-Control': 'no-store',
      'X-Robots-Tag': 'noindex, nofollow',
      'X-Frame-Options': 'DENY',
      'X-Content-Type-Options': 'nosniff',
      'Referrer-Policy': 'same-origin',
      'Content-Security-Policy': `default-src 'none'; script-src 'nonce-${nonce}'; style-src 'nonce-${nonce}'; connect-src 'self'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'`,
    },
  });
}
