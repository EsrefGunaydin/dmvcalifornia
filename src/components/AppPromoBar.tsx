'use client';

import { useEffect, useState } from 'react';
import Image from 'next/image';
import { usePathname } from 'next/navigation';
import { Smartphone } from 'lucide-react';
import { appStoreUrl, APP_QR_IMAGE } from '@/lib/appStore';

interface Pitch {
  /** Shown from the sm breakpoint up. */
  long: string;
  /** Shown on phones: must fit beside the button at 360px. */
  short: string;
  button: string;
  rtl?: boolean;
}

const ENGLISH: Pitch = {
  long: 'DMV Practice Tests for iPhone: study offline, anywhere',
  short: 'Study offline on your iPhone',
  button: 'Get the app',
};

// Pitch in the visitor's language on pages written in that language. Each
// line only promises what the app has in that language: full practice tests
// everywhere except Spanish, where the app has the signs test and flashcards.
const PITCHES: Record<string, Pitch> = {
  es: {
    long: 'App para iPhone: examen de señales y tarjetas de estudio en español, también sin conexión',
    short: 'Estudia en tu iPhone, sin conexión',
    button: 'Descargar',
  },
  zh: {
    long: 'iPhone App 內有中文 DMV 練習題，離線也能用',
    short: 'iPhone App：中文離線練習',
    button: '下載 App',
  },
  vi: {
    long: 'Ứng dụng iPhone có bài thi thử DMV tiếng Việt, dùng được cả khi không có mạng',
    short: 'Luyện thi tiếng Việt trên iPhone',
    button: 'Tải ứng dụng',
  },
  ko: {
    long: '아이폰 앱에서 한국어 DMV 모의고사를 오프라인으로 풀어 보세요',
    short: '아이폰 앱으로 한국어 연습',
    button: '앱 받기',
  },
  tl: {
    long: 'May Tagalog na DMV practice test sa iPhone app, gumagana kahit offline',
    short: 'Tagalog sa iPhone app',
    button: 'Kunin ang app',
  },
  ru: {
    long: 'В приложении для iPhone есть тесты DMV на русском, работает и без интернета',
    short: 'Тесты на русском в iPhone',
    button: 'Скачать',
  },
  hy: {
    long: 'iPhone հավելվածում կան DMV թեստեր հայերենով, աշխատում է նաև առանց ինտերնետի',
    short: 'Հայերեն թեստեր iPhone-ում',
    button: 'Ներբեռնել',
  },
  fa: {
    long: 'اپلیکیشن آیفون آزمون‌های تمرینی DMV به فارسی دارد و بدون اینترنت هم کار می‌کند',
    short: 'آزمون فارسی در اپلیکیشن آیفون',
    button: 'دریافت اپ',
    rtl: true,
  },
  ar: {
    long: 'تطبيق iPhone يتضمن اختبارات DMV تجريبية بالعربية ويعمل بدون إنترنت',
    short: 'اختبارات بالعربية على iPhone',
    button: 'حمّل التطبيق',
    rtl: true,
  },
  pa: {
    long: 'iPhone ਐਪ ਵਿੱਚ ਪੰਜਾਬੀ ਵਿੱਚ DMV ਅਭਿਆਸ ਟੈਸਟ ਹਨ, ਇੰਟਰਨੈੱਟ ਤੋਂ ਬਿਨਾਂ ਵੀ ਚੱਲਦੀ ਹੈ',
    short: 'iPhone ’ਤੇ ਪੰਜਾਬੀ ਵਿੱਚ ਅਭਿਆਸ',
    button: 'ਐਪ ਲਓ',
  },
  hi: {
    long: 'iPhone ऐप में हिंदी में DMV अभ्यास टेस्ट हैं, बिना इंटरनेट के भी चलता है',
    short: 'iPhone पर हिंदी में अभ्यास',
    button: 'ऐप लें',
  },
  tr: {
    long: 'iPhone uygulamasında Türkçe DMV deneme testleri var, internetsiz de çalışır',
    short: 'iPhone’da Türkçe testler',
    button: 'Uygulamayı indir',
  },
};

const HUB_SUFFIX: Record<string, string> = {
  espanol: 'es', chinese: 'zh', vietnamese: 'vi', korean: 'ko', tagalog: 'tl', russian: 'ru',
  armenian: 'hy', farsi: 'fa', arabic: 'ar', punjabi: 'pa', hindi: 'hi', turkish: 'tr',
};

/** Language of pages whose URL alone says it (hubs, simulator, signs tests). */
function langFromPath(path: string): string | null {
  const hub = path.match(/^\/california-dmv-practice-test-([a-z]+)\/?$/);
  if (hub) return HUB_SUFFIX[hub[1]] ?? null;
  const coded = path.match(/^\/(?:practice-test\/simulator|california-dmv-road-signs-test)\/([a-z-]+)\/?$/);
  if (coded) return coded[1];
  if (path.startsWith('/dmv-turkish-test')) return 'tr';
  if (path.startsWith('/muestra-del-examen-escrito-para-licencia-de-manejar')) return 'es';
  return null;
}

const buttonClass =
  'flex-shrink-0 inline-flex items-center min-h-[32px] bg-white text-primary-700 font-bold px-3.5 rounded-full hover:bg-orange-50 transition-colors';

/**
 * Slim app promo strip that lives inside the sticky site header, so it stays
 * in view on every page at every scroll position, for every visitor. The app
 * is iPhone only, so Android visitors get a share button instead of an
 * install link: they can pass it on to someone with an iPhone. Desktop
 * visitors get a QR code on hover, since the link alone cannot install an
 * iPhone app from a computer. Not shown on the app's own page.
 */
export default function AppPromoBar() {
  const pathname = usePathname();
  const [isAndroid, setIsAndroid] = useState(false);
  const [lang, setLang] = useState<string | null>(() => langFromPath(pathname));

  useEffect(() => {
    setIsAndroid(/android/i.test(window.navigator.userAgent));
  }, []);

  // Quiz pages and blog posts carry their language in the markup, not the URL.
  useEffect(() => {
    const fromPage =
      document.querySelector('[data-app-lang]')?.getAttribute('data-app-lang') ??
      document.querySelector('article[lang]')?.getAttribute('lang');
    setLang(langFromPath(pathname) ?? fromPage ?? null);
  }, [pathname]);

  if (pathname === '/mobileapp') return null;

  const pitch = (lang && PITCHES[lang]) || ENGLISH;
  const localized = pitch !== ENGLISH;
  const url = appStoreUrl('sticky_bar');

  const track = (event: string) => {
    if (typeof window.gtag === 'function') {
      window.gtag('event', event, { variant: 'sticky_bar', promo_lang: localized ? lang : 'en' });
    }
  };

  const share = async () => {
    track('app_promo_share');
    if (typeof navigator.share === 'function') {
      try {
        await navigator.share({
          title: 'DMV Practice Tests for iPhone',
          text: 'Free California DMV practice tests for iPhone',
          url,
        });
        return;
      } catch (err) {
        // Closing the share sheet is not an error; anything else falls through.
        if ((err as Error)?.name === 'AbortError') return;
      }
    }
    window.open(url, '_blank', 'noopener,noreferrer');
  };

  return (
    <div className="bg-primary text-white" data-app-promo-bar>
      <div
        className="container mx-auto px-4 py-1.5 flex items-center justify-center gap-3 text-xs sm:text-sm"
        dir={!isAndroid && pitch.rtl ? 'rtl' : undefined}
      >
        <Smartphone className="w-4 h-4 flex-shrink-0 text-white" aria-hidden="true" />
        <p className="font-semibold min-w-0 truncate" lang={!isAndroid && localized ? lang ?? undefined : undefined}>
          {isAndroid ? (
            'Our DMV practice app is on iPhone'
          ) : (
            <>
              <span className="hidden sm:inline">{pitch.long}</span>
              <span className="sm:hidden">{pitch.short}</span>
            </>
          )}
        </p>
        {isAndroid ? (
          <button type="button" onClick={share} className={buttonClass}>
            Share the app
          </button>
        ) : (
          <span className="relative group flex-shrink-0">
            <a
              href={url}
              target="_blank"
              rel="noopener noreferrer"
              onClick={() => track('app_promo_click')}
              className={buttonClass}
            >
              {pitch.button}
            </a>
            {/* Desktop only: scan instead of click */}
            <span
              dir="ltr"
              className="hidden lg:group-hover:block lg:group-focus-within:block absolute left-1/2 -translate-x-1/2 top-full pt-2 z-50"
            >
              <span className="block w-44 bg-white text-gray-900 rounded-2xl shadow-xl border border-gray-200 p-3 text-center">
                <Image src={APP_QR_IMAGE} alt="QR code for DMV Practice Tests: CA Exam on the App Store" width={152} height={152} className="rounded-lg mx-auto" />
                <span className="block text-xs font-semibold mt-2">Scan with your iPhone camera</span>
              </span>
            </span>
          </span>
        )}
      </div>
    </div>
  );
}
