'use client';

import { useEffect, useState } from 'react';
import { usePathname } from 'next/navigation';
import { Smartphone } from 'lucide-react';

const APP_STORE_URL = 'https://apps.apple.com/app/dmv-practice-exams/id6754900213';

/**
 * Slim app promo strip that lives inside the sticky site header, so it stays
 * in view on every page at every scroll position, on phones and desktops.
 * Hidden on Android (the app is iOS only) and on the app's own page.
 */
export default function AppPromoBar() {
  const pathname = usePathname();
  const [isAndroid, setIsAndroid] = useState(false);

  useEffect(() => {
    setIsAndroid(/android/i.test(window.navigator.userAgent));
  }, []);

  if (isAndroid || pathname === '/mobileapp') return null;

  const trackClick = () => {
    if (typeof window.gtag === 'function') {
      window.gtag('event', 'app_promo_click', { variant: 'sticky_bar' });
    }
  };

  return (
    <div className="bg-dmv-950 text-white">
      <div className="container mx-auto px-4 py-1.5 flex items-center justify-center gap-3 text-xs sm:text-sm">
        <Smartphone className="w-4 h-4 flex-shrink-0 text-dmv-200" aria-hidden="true" />
        <p className="font-medium min-w-0 truncate">
          <span className="hidden sm:inline">DMV Practice Exams for iPhone: study offline, anywhere</span>
          <span className="sm:hidden">Study offline on your iPhone</span>
        </p>
        <a
          href={APP_STORE_URL}
          target="_blank"
          rel="noopener noreferrer"
          onClick={trackClick}
          className="flex-shrink-0 inline-flex items-center min-h-[32px] bg-white text-dmv-950 font-bold px-3.5 rounded-full hover:bg-dmv-100 transition-colors"
        >
          Get the app
        </a>
      </div>
    </div>
  );
}
