import { getMongoClient } from './mongodb';

/**
 * Ad settings for the iPhone app, edited at /admin and read by the app from
 * /api/app-config. The app keeps its own copy of these limits and defaults in
 * ios-native/DMVCalifornia/Ads/AdSettings.swift: change both together.
 */
export interface AdSettings {
  adsEnabled: boolean;
  fullScreenEnabled: boolean;
  bannersEnabled: boolean;
  nativeEnabled: boolean;
  /** Answers between two full-screen ads. */
  answersBetweenAds: number;
  /** Full-screen ad after a score is sent to the leaderboard. */
  fullScreenAfterScore: boolean;
  /** Shortest time between two full-screen ads. */
  minSecondsBetweenAds: number;
  peakEnabled: boolean;
  /** Hours in California time, 0 to 23. The end hour is not included. */
  peakStartHour: number;
  peakEndHour: number;
  peakAnswersBetweenAds: number;
}

export const DEFAULT_AD_SETTINGS: AdSettings = {
  adsEnabled: true,
  fullScreenEnabled: true,
  bannersEnabled: true,
  nativeEnabled: true,
  answersBetweenAds: 10,
  fullScreenAfterScore: true,
  minSecondsBetweenAds: 60,
  peakEnabled: false,
  peakStartHour: 17,
  peakEndHour: 21,
  peakAnswersBetweenAds: 10,
};

export const AD_LIMITS = {
  answers: { min: 5, max: 50 },
  seconds: { min: 60, max: 900 },
  hour: { min: 0, max: 23 },
} as const;

function clamp(value: unknown, fallback: number, { min, max }: { min: number; max: number }): number {
  if (typeof value !== 'number' || !Number.isFinite(value)) return fallback;
  return Math.min(max, Math.max(min, Math.round(value)));
}

/** Turns anything into valid settings: unknown fields dropped, numbers kept in range. */
export function cleanAdSettings(input: unknown): AdSettings {
  const raw = (input && typeof input === 'object' ? input : {}) as Record<string, unknown>;
  const d = DEFAULT_AD_SETTINGS;
  const bool = (value: unknown, fallback: boolean) => (typeof value === 'boolean' ? value : fallback);
  return {
    adsEnabled: bool(raw.adsEnabled, d.adsEnabled),
    fullScreenEnabled: bool(raw.fullScreenEnabled, d.fullScreenEnabled),
    bannersEnabled: bool(raw.bannersEnabled, d.bannersEnabled),
    nativeEnabled: bool(raw.nativeEnabled, d.nativeEnabled),
    answersBetweenAds: clamp(raw.answersBetweenAds, d.answersBetweenAds, AD_LIMITS.answers),
    fullScreenAfterScore: bool(raw.fullScreenAfterScore, d.fullScreenAfterScore),
    minSecondsBetweenAds: clamp(raw.minSecondsBetweenAds, d.minSecondsBetweenAds, AD_LIMITS.seconds),
    peakEnabled: bool(raw.peakEnabled, d.peakEnabled),
    peakStartHour: clamp(raw.peakStartHour, d.peakStartHour, AD_LIMITS.hour),
    peakEndHour: clamp(raw.peakEndHour, d.peakEndHour, AD_LIMITS.hour),
    peakAnswersBetweenAds: clamp(raw.peakAnswersBetweenAds, d.peakAnswersBetweenAds, AD_LIMITS.answers),
  };
}

interface SettingsDoc {
  _id: string;
  ads: AdSettings;
  updatedAt: Date;
}

async function settingsCollection() {
  const client = await getMongoClient();
  return client.db('dmvcalifornia').collection<SettingsDoc>('app_settings');
}

export async function readAdSettings(): Promise<{ ads: AdSettings; updatedAt: Date | null }> {
  const doc = await (await settingsCollection()).findOne({ _id: 'ios' });
  return { ads: cleanAdSettings(doc?.ads), updatedAt: doc?.updatedAt ?? null };
}

export async function saveAdSettings(input: unknown): Promise<{ ads: AdSettings; updatedAt: Date }> {
  const ads = cleanAdSettings(input);
  const updatedAt = new Date();
  await (await settingsCollection()).updateOne({ _id: 'ios' }, { $set: { ads, updatedAt } }, { upsert: true });
  return { ads, updatedAt };
}
