'use client';

import Image from 'next/image';
import { Smartphone } from 'lucide-react';
import { appStoreUrl, APP_QR_IMAGE, APP_QUESTIONS, APP_TEST_LANGUAGES } from '@/lib/appStore';

interface ResultsAppAskProps {
  passed: boolean;
  incorrect: number;
  /** Quiz language code, e.g. 'en', 'es', 'ko'. */
  language?: string;
}

/**
 * App ask shown right under the score, worded for the result the person just
 * got. Finishing a test is when someone is most likely to want more practice,
 * so this sits above the fold instead of far down the page.
 */
export default function ResultsAppAsk({ passed, incorrect, language }: ResultsAppAskProps) {
  const url = appStoreUrl(passed ? 'results_passed' : 'results_failed');
  const isSpanish = language === 'es';
  const appLanguage = language ? APP_TEST_LANGUAGES[language] : undefined;

  let heading: string;
  let text: string;
  if (isSpanish) {
    // The app has no full Spanish tests yet, so this only promises what it has.
    heading = passed ? 'Sigue practicando en tu iPhone' : `Fallaste ${incorrect}. Sigue practicando en tu iPhone`;
    text = 'La app gratuita funciona sin conexión e incluye el examen de señales y tarjetas de estudio en español.';
  } else {
    heading = passed
      ? 'Passed. Stay sharp until test day.'
      : `You missed ${incorrect}. Keep practicing on your iPhone.`;
    text = passed
      ? 'A few questions a day in the free iPhone app keeps it fresh. It works offline, and a home screen widget tracks your daily streak.'
      : `The free iPhone app has ${APP_QUESTIONS} questions that work offline, and a home screen widget that tracks your daily streak.`;
    if (appLanguage) text += ` Includes ${appLanguage} practice tests.`;
  }

  const trackClick = () => {
    if (typeof window.gtag === 'function') {
      window.gtag('event', 'app_promo_click', { variant: passed ? 'results_passed' : 'results_failed' });
    }
  };

  return (
    <div className="bg-dmv-950 text-white rounded-2xl p-5 md:p-6 mb-6 flex flex-col md:flex-row md:items-center gap-4 md:gap-6">
      <span className="hidden md:flex flex-shrink-0 w-14 h-14 rounded-2xl bg-white/10 items-center justify-center" aria-hidden="true">
        <Smartphone className="w-7 h-7" />
      </span>
      <div className="flex-1 min-w-0">
        <h2 className="text-xl font-extrabold leading-snug">{heading}</h2>
        <p className="text-dmv-100 text-[15px] leading-relaxed mt-1">{text}</p>
      </div>
      <div className="flex-shrink-0 flex items-center gap-4">
        <div className="hidden md:block text-center">
          <Image src={APP_QR_IMAGE} alt="QR code for the DMV Practice Exams app" width={76} height={76} className="rounded-lg bg-white p-1" />
          <p className="text-xs text-dmv-200 mt-1">{isSpanish ? 'Escanea' : 'Scan to download'}</p>
        </div>
        <a href={url} target="_blank" rel="noopener noreferrer" onClick={trackClick} className="block hover:opacity-80 transition-opacity">
          <Image src="/images/app-store-badge.svg" alt="Download on the App Store" width={160} height={48} />
        </a>
      </div>
    </div>
  );
}
