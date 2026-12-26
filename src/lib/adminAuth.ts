import { createHash, createHmac, scrypt, timingSafeEqual } from 'crypto';
import type { NextRequest } from 'next/server';
import { getMongoClient } from './mongodb';

/**
 * Login for /admin. There is one account, kept in three environment variables
 * made by `node scripts/create-admin-login.mjs`:
 *
 *   ADMIN_EMAIL           the login email
 *   ADMIN_PASSWORD_HASH   scrypt hash; the password itself is never stored
 *   ADMIN_SESSION_SECRET  signs the login cookie
 *
 * If any of them is missing, nobody can log in.
 */
const IS_PRODUCTION = process.env.NODE_ENV === 'production';
export const SESSION_COOKIE = IS_PRODUCTION ? '__Host-admin' : 'admin';
const SESSION_SECONDS = 12 * 60 * 60;
const MAX_ATTEMPTS = 5;
const ATTEMPT_WINDOW_MS = 15 * 60 * 1000;

function config() {
  const email = process.env.ADMIN_EMAIL?.trim().toLowerCase();
  const passwordHash = process.env.ADMIN_PASSWORD_HASH?.trim();
  const secret = process.env.ADMIN_SESSION_SECRET?.trim();
  if (!email || !passwordHash || !secret || secret.length < 32) return null;
  return { email, passwordHash, secret };
}

export function isAdminConfigured(): boolean {
  return config() !== null;
}

function sameText(a: string, b: string): boolean {
  const digest = (value: string) => createHash('sha256').update(value).digest();
  return timingSafeEqual(digest(a), digest(b));
}

/** Hash format: scrypt:<salt>:<key>, both base64url. */
async function passwordMatches(password: string, stored: string): Promise<boolean> {
  const [kind, salt, key] = stored.split(':');
  if (kind !== 'scrypt' || !salt || !key) return false;
  const expected = Buffer.from(key, 'base64url');
  if (expected.length !== 64) return false;
  const actual = await new Promise<Buffer>((resolve, reject) => {
    scrypt(password, Buffer.from(salt, 'base64url'), 64, { N: 32768, r: 8, p: 1, maxmem: 64 * 1024 * 1024 }, (err, out) =>
      err ? reject(err) : resolve(out),
    );
  });
  return timingSafeEqual(actual, expected);
}

export async function checkLogin(email: string, password: string): Promise<boolean> {
  const settings = config();
  if (!settings) return false;
  // Both checks always run, so timing does not reveal whether the email exists.
  const passwordOk = await passwordMatches(password, settings.passwordHash);
  const emailOk = sameText(email.trim().toLowerCase(), settings.email);
  return passwordOk && emailOk;
}

// The password hash is part of the signing key, so a new password ends every
// open session.
function sign(payload: string, settings: { passwordHash: string; secret: string }): string {
  return createHmac('sha256', `${settings.secret}:${settings.passwordHash}`).update(payload).digest('base64url');
}

export function createSession(): { value: string; maxAge: number } | null {
  const settings = config();
  if (!settings) return null;
  const expires = String(Math.floor(Date.now() / 1000) + SESSION_SECONDS);
  return { value: `${expires}.${sign(expires, settings)}`, maxAge: SESSION_SECONDS };
}

export function isLoggedIn(request: NextRequest): boolean {
  const settings = config();
  const [expires, signature] = (request.cookies.get(SESSION_COOKIE)?.value ?? '').split('.');
  if (!settings || !expires || !signature) return false;
  return sameText(signature, sign(expires, settings)) && Number(expires) > Date.now() / 1000;
}

export const sessionCookieOptions = {
  httpOnly: true,
  secure: IS_PRODUCTION,
  sameSite: 'strict' as const,
  path: '/',
};

/** Refuses form posts that come from another website. */
export function isSameSite(request: NextRequest): boolean {
  const origin = request.headers.get('origin');
  if (!origin) return false;
  try {
    return new URL(origin).host === request.headers.get('host');
  } catch {
    return false;
  }
}

// MARK: Login attempts

interface AttemptDoc {
  _id: string;
  count: number;
  resetAt: Date;
}

async function attempts() {
  const client = await getMongoClient();
  return client.db('dmvcalifornia').collection<AttemptDoc>('admin_login_attempts');
}

function visitorKey(request: NextRequest): string {
  const ip = request.headers.get('x-real-ip') ?? request.headers.get('x-forwarded-for')?.split(',')[0] ?? 'unknown';
  // Only a keyed hash of the address is stored.
  return createHmac('sha256', process.env.ADMIN_SESSION_SECRET ?? '').update(ip.trim()).digest('hex');
}

/** Counts this attempt first, then says whether it may go ahead. */
export async function allowLoginAttempt(request: NextRequest): Promise<boolean> {
  const now = new Date();
  const expired = { $lte: [{ $ifNull: ['$resetAt', now] }, now] };
  const doc = await (await attempts()).findOneAndUpdate(
    { _id: visitorKey(request) },
    [
      {
        $set: {
          count: { $cond: [expired, 1, { $add: ['$count', 1] }] },
          resetAt: { $cond: [expired, new Date(now.getTime() + ATTEMPT_WINDOW_MS), '$resetAt'] },
        },
      },
    ],
    { upsert: true, returnDocument: 'after' },
  );
  return (doc?.count ?? MAX_ATTEMPTS + 1) <= MAX_ATTEMPTS;
}

export async function clearLoginAttempts(request: NextRequest): Promise<void> {
  await (await attempts()).deleteOne({ _id: visitorKey(request) });
}
