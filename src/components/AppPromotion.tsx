'use client';

import Link from 'next/link';
import Image from 'next/image';
import { Smartphone } from 'lucide-react';
import { appStoreUrl as buildAppStoreUrl, APP_QUESTIONS, APP_TESTS, APP_LANGUAGES } from '@/lib/appStore';

interface AppPromotionProps {
  variant?: 'banner' | 'sidebar' | 'compact';
  className?: string;
}

export default function AppPromotion({ variant = 'sidebar', className = '' }: AppPromotionProps) {
  const appStoreUrl = buildAppStoreUrl(`promo_${variant}`);

  const trackClick = () => {
    if (typeof window.gtag === 'function') window.gtag('event', 'app_promo_click', { variant });
  };

  // Banner variant - Full width promotional banner
  if (variant === 'banner') {
    return (
      <div className={`bg-gradient-to-r from-primary-500 to-primary-600 text-white rounded-xl shadow-lg overflow-hidden ${className}`}>
        <div className="flex flex-col md:flex-row items-center justify-between gap-6 p-6 md:p-8">
          <div className="flex items-center gap-4">
            <div className="flex-shrink-0 bg-white rounded-2xl p-2 shadow-lg">
              <Image
                src="/images/dmv-qrcode.png"
                alt="Scan to download DMV California app"
                width={96}
                height={96}
                className="rounded-lg"
              />
            </div>
            <div className="flex-1">
              <h3 className="text-xl md:text-2xl font-bold mb-1">
                DMV Practice Exams for iPhone
              </h3>
              <p className="text-white/90 text-sm md:text-base">
                {APP_QUESTIONS} questions in {APP_LANGUAGES} languages that work offline, plus a home screen widget that tracks your daily streak
              </p>
            </div>
          </div>
          <a
            href={appStoreUrl}
            target="_blank"
            rel="noopener noreferrer"
            onClick={trackClick}
            className="flex-shrink-0 hover:opacity-80 transition-opacity"
          >
            <Image
              src="/images/app-store-badge.svg"
              alt="Download on the App Store"
              width={200}
              height={60}
              className="drop-shadow-lg w-[160px] md:w-[200px]"
            />
          </a>
        </div>
      </div>
    );
  }

  // Compact variant - one slim row: icon, title, small App Store badge
  if (variant === 'compact') {
    return (
      <div className={`bg-gradient-to-br from-primary-50 to-white border border-primary-200 rounded-lg p-3 ${className}`}>
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 bg-primary-100 rounded-lg flex items-center justify-center flex-shrink-0">
            <Smartphone className="w-4 h-4 text-primary" />
          </div>
          <div className="flex-1 min-w-0">
            <h4 className="font-bold text-gray-900 text-sm leading-tight">DMV practice app</h4>
            <p className="text-xs text-gray-600">Study offline on iPhone</p>
          </div>
          <a
            href={appStoreUrl}
            target="_blank"
            rel="noopener noreferrer"
            onClick={trackClick}
            className="flex-shrink-0 hover:opacity-80 transition-opacity"
          >
            <Image
              src="/images/app-store-badge.svg"
              alt="Download on the App Store"
              width={96}
              height={32}
              style={{ width: 96, height: 'auto' }}
            />
          </a>
        </div>
      </div>
    );
  }

  // Default sidebar variant - Card-style promotion
  return (
    <div className={`bg-gradient-to-br from-orange-50 to-white border-2 border-primary-200 rounded-xl shadow-lg overflow-hidden ${className}`}>
      <div className="p-6">
        <div className="flex items-center gap-3 mb-4">
          <div className="w-14 h-14 bg-primary-100 rounded-2xl flex items-center justify-center flex-shrink-0">
            <Smartphone className="w-7 h-7 text-primary" />
          </div>
          <div>
            <h3 className="font-bold text-gray-900 text-lg">Mobile App</h3>
            <p className="text-xs text-primary-600">Now Available on iOS</p>
          </div>
        </div>

        <p className="text-gray-700 text-sm mb-4 leading-relaxed">
          Practice on your iPhone with {APP_QUESTIONS} questions in {APP_LANGUAGES} languages. It works offline, and a home screen widget tracks your daily streak.
        </p>

        <div className="space-y-2 mb-5">
          <div className="flex items-center gap-2 text-sm text-gray-600">
            <svg className="w-4 h-4 text-primary flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
              <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
            </svg>
            <span>{APP_TESTS} practice tests</span>
          </div>
          <div className="flex items-center gap-2 text-sm text-gray-600">
            <svg className="w-4 h-4 text-primary flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
              <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
            </svg>
            <span>Flashcards and bookmarked questions</span>
          </div>
          <div className="flex items-center gap-2 text-sm text-gray-600">
            <svg className="w-4 h-4 text-primary flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
              <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
            </svg>
            <span>Works offline</span>
          </div>
          <div className="flex items-center gap-2 text-sm text-gray-600">
            <svg className="w-4 h-4 text-primary flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
              <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
            </svg>
            <span>Home screen streak widget</span>
          </div>
        </div>

        {/* QR Code and App Store Badge */}
        <div className="flex items-center justify-center gap-4 mb-4">
          {/* QR Code */}
          <div className="text-center">
            <Image
              src="/images/dmv-qrcode.png"
              alt="Scan to download DMV California app"
              width={70}
              height={70}
              className="rounded-lg border border-gray-200"
            />
            <p className="text-xs text-gray-500 mt-1">Scan me</p>
          </div>

          <a
            href={appStoreUrl}
            target="_blank"
            rel="noopener noreferrer"
            onClick={trackClick}
            className="block hover:opacity-80 transition-opacity"
          >
            <Image
              src="/images/app-store-badge.svg"
              alt="Download on the App Store"
              width={140}
              height={42}
            />
          </a>
        </div>

        <div className="pt-4 border-t border-gray-200">
          <Link href="/mobileapp" className="text-primary hover:text-primary-600 text-sm font-semibold flex items-center justify-center gap-1">
            Learn More
            <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
            </svg>
          </Link>
        </div>
      </div>
    </div>
  );
}
