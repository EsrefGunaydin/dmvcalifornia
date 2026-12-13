'use client';

import Image from 'next/image';
import { Smartphone } from 'lucide-react';
import { appStoreUrl, APP_QUESTIONS, APP_LANGUAGES } from '@/lib/appStore';

const APP_STORE_URL = appStoreUrl('blog_inline');

export default function InlineAppPromotion() {
  const trackClick = () => {
    if (typeof window.gtag === 'function') window.gtag('event', 'app_promo_click', { variant: 'inline' });
  };

  return (
    <div className="my-8 not-prose">
      <div className="bg-gradient-to-r from-primary-50 to-orange-50 border-2 border-primary-200 rounded-xl p-6 shadow-sm">
        <div className="flex flex-col sm:flex-row items-center gap-4">
          <div className="flex-shrink-0">
            <div className="w-16 h-16 bg-primary/10 rounded-2xl flex items-center justify-center">
              <Smartphone className="w-8 h-8 text-primary" />
            </div>
          </div>
          <div className="flex-1 text-center sm:text-left">
            <h3 className="text-lg font-bold text-gray-900 mb-1">
              Preparing for your DMV test?
            </h3>
            <p className="text-gray-600 text-sm mb-3">
              Our free iPhone app has {APP_QUESTIONS} practice questions in {APP_LANGUAGES} languages. It works offline, and a home screen widget tracks your daily streak.
            </p>
            <a
              href={APP_STORE_URL}
              target="_blank"
              rel="noopener noreferrer"
              onClick={trackClick}
              className="inline-block hover:opacity-80 transition-opacity"
            >
              <Image
                src="/images/app-store-badge.svg"
                alt="Download on the App Store"
                width={140}
                height={42}
              />
            </a>
          </div>
        </div>
      </div>
    </div>
  );
}
