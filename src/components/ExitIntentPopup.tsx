'use client';

import { useEffect, useState, useCallback } from 'react';
import Image from 'next/image';
import { Smartphone } from 'lucide-react';
import { appStoreUrl, APP_QUESTIONS, APP_LANGUAGES } from '@/lib/appStore';

const APP_STORE_URL = appStoreUrl('exit_popup');
const STORAGE_KEY = 'exitIntentDismissed';
const COOLDOWN_DAYS = 7;
const ENTRY_KEY = 'siteEntryTime';
// Minimum time on the site before the popup is allowed to appear at all.
const MIN_TIME_ON_SITE_MS = 15000;
// How far below the top edge the cursor must have been to count as "in the page".
const POINTER_IN_PAGE_Y = 50;

export default function ExitIntentPopup() {
  const [isVisible, setIsVisible] = useState(false);
  const [hasTriggered, setHasTriggered] = useState(false);

  const handleClose = useCallback(() => {
    setIsVisible(false);
    // Store dismissal with timestamp
    localStorage.setItem(STORAGE_KEY, Date.now().toString());
  }, []);

  useEffect(() => {
    // Check if popup was recently dismissed
    const dismissedTime = localStorage.getItem(STORAGE_KEY);
    if (dismissedTime) {
      const daysSinceDismissed = (Date.now() - parseInt(dismissedTime)) / (1000 * 60 * 60 * 24);
      if (daysSinceDismissed < COOLDOWN_DAYS) {
        return; // Don't show popup during cooldown period
      }
    }

    // Nobody is "about to leave" seconds after arriving. Track when this visit
    // started (sessionStorage, so a reload doesn't reset the clock) and keep
    // both triggers disarmed until the visitor has been here a while.
    let entryTime = Date.now();
    try {
      const stored = parseInt(sessionStorage.getItem(ENTRY_KEY) ?? '', 10);
      if (Number.isFinite(stored)) {
        entryTime = stored;
      } else {
        sessionStorage.setItem(ENTRY_KEY, entryTime.toString());
      }
    } catch {
      // sessionStorage unavailable (private mode etc.): fall back to this page load
    }
    const hasBeenHereLongEnough = () => Date.now() - entryTime >= MIN_TIME_ON_SITE_MS;

    // The cursor has to have been inside the page before leaving it counts.
    // Without this, a cursor that starts up in the tab bar or address bar
    // (the normal state right after opening the site) fires the popup the
    // first time it grazes the top edge.
    let pointerSeenInPage = false;
    const handleMouseMove = (e: MouseEvent) => {
      if (e.clientY > POINTER_IN_PAGE_Y) {
        pointerSeenInPage = true;
        document.removeEventListener('mousemove', handleMouseMove);
      }
    };

    // Exit intent detection for desktop
    const handleMouseLeave = (e: MouseEvent) => {
      // Only trigger when the mouse leaves the window through the top of the viewport
      if (
        e.clientY <= 0 &&
        e.relatedTarget === null &&
        pointerSeenInPage &&
        hasBeenHereLongEnough() &&
        !hasTriggered
      ) {
        setHasTriggered(true);
        setIsVisible(true);
      }
    };

    // Mobile has no mouse, so approximate exit intent with a scroll gesture:
    // a real user scrolling back up toward the top after reading a decent
    // amount of the page (a common "I'm about to leave" motion), rather than
    // the small back-and-forth scrolls people make while reading.
    const SCROLL_DEPTH_THRESHOLD = 400;
    const SCROLL_UP_THRESHOLD = 80;
    let maxScrollY = 0;
    let lastScrollY = window.scrollY;
    let ticking = false;

    const handleScroll = () => {
      if (ticking) return;
      ticking = true;
      requestAnimationFrame(() => {
        const currentY = window.scrollY;
        maxScrollY = Math.max(maxScrollY, currentY);
        const scrolledUpBy = lastScrollY - currentY;

        if (
          !hasTriggered &&
          hasBeenHereLongEnough() &&
          maxScrollY > SCROLL_DEPTH_THRESHOLD &&
          scrolledUpBy > SCROLL_UP_THRESHOLD
        ) {
          setHasTriggered(true);
          setIsVisible(true);
        }

        lastScrollY = currentY;
        ticking = false;
      });
    };

    // The scroll gesture is a stand-in for exit intent on touch devices only.
    // With a mouse wheel a single notch up already exceeds the threshold, so
    // on desktop it fired on ordinary reading; desktop has mouseleave instead.
    const isTouchDevice = window.matchMedia('(hover: none) and (pointer: coarse)').matches;

    // Add event listeners
    document.addEventListener('mousemove', handleMouseMove, { passive: true });
    document.addEventListener('mouseleave', handleMouseLeave);
    if (isTouchDevice) {
      window.addEventListener('scroll', handleScroll, { passive: true });
    }

    // Cleanup
    return () => {
      document.removeEventListener('mousemove', handleMouseMove);
      document.removeEventListener('mouseleave', handleMouseLeave);
      window.removeEventListener('scroll', handleScroll);
    };
  }, [hasTriggered]);

  // Handle escape key
  useEffect(() => {
    const handleEscape = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && isVisible) {
        handleClose();
      }
    };

    document.addEventListener('keydown', handleEscape);
    return () => document.removeEventListener('keydown', handleEscape);
  }, [isVisible, handleClose]);

  if (!isVisible) return null;

  return (
    <div className="fixed inset-0 z-[100000] flex items-center justify-center p-4">
      {/* Backdrop */}
      <div
        className="absolute inset-0 bg-black/60 backdrop-blur-sm"
        onClick={handleClose}
      />

      {/* Modal */}
      <div className="relative bg-white rounded-2xl shadow-2xl max-w-md w-full overflow-hidden animate-in zoom-in-95 fade-in duration-300">
        {/* Close button */}
        <button
          onClick={handleClose}
          className="absolute top-4 right-4 z-10 w-8 h-8 flex items-center justify-center rounded-full bg-gray-100 hover:bg-gray-200 transition-colors"
          aria-label="Close popup"
        >
          <svg className="w-5 h-5 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>

        {/* Header with gradient */}
        <div className="bg-gradient-to-r from-primary to-primary-600 text-white p-6 text-center">
          <div className="w-16 h-16 bg-white/20 rounded-2xl flex items-center justify-center mx-auto mb-4">
            <Smartphone className="w-8 h-8 text-white" />
          </div>
          <h2 className="text-2xl font-bold mb-2">Before you go</h2>
          <p className="text-white/90">
            Take your DMV practice anywhere with our free iPhone app.
          </p>
        </div>

        {/* Content */}
        <div className="p-6">
          {/* Features */}
          <div className="space-y-3 mb-6">
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center flex-shrink-0">
                <svg className="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                </svg>
              </div>
              <span className="text-gray-700">{APP_QUESTIONS} practice questions in {APP_LANGUAGES} languages</span>
            </div>
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center flex-shrink-0">
                <svg className="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                </svg>
              </div>
              <span className="text-gray-700">Works offline, no internet needed</span>
            </div>
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center flex-shrink-0">
                <svg className="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                </svg>
              </div>
              <span className="text-gray-700">Home screen widget for your daily streak</span>
            </div>
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center flex-shrink-0">
                <svg className="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                </svg>
              </div>
              <span className="text-gray-700">Flashcards and bookmarked questions</span>
            </div>
          </div>

          {/* CTA with QR Code */}
          <div className="flex flex-col sm:flex-row items-center justify-center gap-6">
            {/* QR Code - visible on desktop */}
            <div className="hidden sm:block text-center">
              <Image
                src="/images/dmv-qrcode.png"
                alt="Scan to download DMV California app"
                width={100}
                height={100}
                className="rounded-lg border-2 border-gray-200"
              />
              <p className="text-xs text-gray-500 mt-1">Scan with phone</p>
            </div>

            {/* App Store Badge */}
            <a
              href={APP_STORE_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="block"
              onClick={() => {
                if (typeof window.gtag === 'function') window.gtag('event', 'app_promo_click', { variant: 'exit_popup' });
                handleClose();
              }}
            >
              <Image
                src="/images/app-store-badge.svg"
                alt="Download on the App Store"
                width={180}
                height={54}
                className="hover:opacity-80 transition-opacity"
              />
            </a>
          </div>

          {/* Skip link */}
          <button
            onClick={handleClose}
            className="w-full mt-4 text-gray-500 hover:text-gray-700 text-sm transition-colors"
          >
            No thanks, I'll continue on the website
          </button>
        </div>
      </div>
    </div>
  );
}
