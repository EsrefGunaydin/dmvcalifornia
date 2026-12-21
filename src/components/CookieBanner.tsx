'use client';

import { useState, useEffect } from 'react';

export default function CookieBanner() {
  const [showBanner, setShowBanner] = useState(false);

  useEffect(() => {
    // Check if user has already accepted cookies
    const cookiesAccepted = localStorage.getItem('cookiesAccepted');
    if (!cookiesAccepted) {
      setShowBanner(true);
    }
  }, []);

  const handleAccept = () => {
    localStorage.setItem('cookiesAccepted', 'true');
    setShowBanner(false);
  };

  if (!showBanner) return null;

  return (
    <div
      role="region"
      aria-label="Cookie notice"
      className="fixed bottom-0 left-0 right-0 bg-gray-900 text-white shadow-2xl z-50 pb-[env(safe-area-inset-bottom)] animate-in slide-in-from-bottom duration-300"
    >
      <div className="container mx-auto px-4 py-2 flex items-center justify-between md:justify-center gap-4">
        <p className="text-xs sm:text-sm leading-snug">
          We use cookies for analytics and ads.{' '}
          <a href="/privacy-policy" className="underline hover:text-primary-300 whitespace-nowrap">
            Privacy Policy
          </a>
        </p>
        <button
          onClick={handleAccept}
          className="flex-shrink-0 min-h-[44px] bg-primary-600 hover:bg-primary-700 text-white px-5 rounded-lg text-sm font-semibold transition-colors"
        >
          Accept
        </button>
      </div>
    </div>
  );
}
