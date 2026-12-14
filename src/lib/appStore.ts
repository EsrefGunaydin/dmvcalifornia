// One place for the iPhone app's link and the facts we quote about it.
// No 'use client' here on purpose: server components and the plain-HTML
// blog snippet import these too.

export const APP_STORE_ID = '6754900213';
const APP_STORE_BASE = `https://apps.apple.com/app/dmv-practice-exams/id${APP_STORE_ID}`;

// Apple only counts a campaign (ct) when the link also carries the account's
// provider token (pt), from App Store Connect > Analytics > Campaign links.
// Set NEXT_PUBLIC_APP_STORE_PROVIDER_TOKEN to turn on per-placement install
// reporting; until then every placement uses the plain link.
const PROVIDER_TOKEN = process.env.NEXT_PUBLIC_APP_STORE_PROVIDER_TOKEN ?? '';

/** App Store link for one placement, e.g. appStoreUrl('results'). */
export function appStoreUrl(placement: string): string {
  if (!PROVIDER_TOKEN) return APP_STORE_BASE;
  const ct = placement.replace(/[^a-zA-Z0-9_-]/g, '_').slice(0, 40);
  return `${APP_STORE_BASE}?pt=${encodeURIComponent(PROVIDER_TOKEN)}&ct=web_${ct}&mt=8`;
}

/** Target of public/images/dmv-qrcode.png (the same listing, no tracking). */
export const APP_QR_IMAGE = '/images/dmv-qrcode.png';

// Counted from the data bundled in version 2.2 (December 2026), listed on the
// App Store as "DMV Practice Tests: CA Exam": 83 tests and 1,982 questions.
// Recount when the app ships new content; the app's data does not sync with
// the website's.
export const APP_QUESTIONS = '1,900+';
export const APP_TESTS = '83';
export const APP_LANGUAGES = '13';
export const APP_MIN_IOS = '16.0';

/** Languages the app has full practice tests in (Spanish is signs and flashcards only). */
export const APP_TEST_LANGUAGES: Record<string, string> = {
  zh: 'Chinese',
  vi: 'Vietnamese',
  ko: 'Korean',
  tl: 'Tagalog',
  ru: 'Russian',
  hy: 'Armenian',
  fa: 'Farsi',
  ar: 'Arabic',
  pa: 'Punjabi',
  hi: 'Hindi',
  tr: 'Turkish',
};
