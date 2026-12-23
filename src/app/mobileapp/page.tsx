import Link from 'next/link';
import Image from 'next/image';
import { FileText, Layers, Check, BarChart3, Download, Flame, Bookmark } from 'lucide-react';
import Header from '@/components/Header';
import Footer from '@/components/Footer';
import CookieBanner from '@/components/CookieBanner';
import type { Metadata } from 'next';
import { SectionHeading } from '@/components/landing/ui';
import { appStoreUrl, APP_QR_IMAGE, APP_QUESTIONS, APP_TESTS, APP_LANGUAGES, APP_MIN_IOS } from '@/lib/appStore';

export const metadata: Metadata = {
  title: 'DMV Practice Tests: CA Exam - iOS App',
  description: 'Download DMV Practice Tests: CA Exam for iPhone. Study for your California DMV written test with practice tests, flashcards, and study guides, online or offline.',
  keywords: [
    'DMV California mobile app',
    'California DMV app',
    'DMV practice test app',
    'DMV test iOS app',
    'California permit test app',
    'DMV flashcards app',
    'driving test app'
  ],
  openGraph: {
    title: 'DMV Practice Tests: CA Exam - iOS App',
    description: 'Download DMV Practice Tests: CA Exam for iPhone. Study for your California DMV written test with practice tests, flashcards, and study guides.',
    type: 'website',
    url: 'https://dmvcalifornia.us/mobileapp',
  },
};

const APP_STORE_URL = appStoreUrl('app_page');

// Features and counts are checked against the version live on the App Store.
const FEATURES = [
  { Icon: FileText, title: 'Practice tests', text: `${APP_TESTS} tests and ${APP_QUESTIONS} questions based on the official California DMV handbook, in ${APP_LANGUAGES} languages.` },
  { Icon: Layers, title: 'Interactive flashcards', text: 'Study 72 essential DMV questions at your own pace, across 5 sets.' },
  { Icon: Check, title: 'Instant feedback', text: 'A detailed explanation for every answer, so you learn from your mistakes.' },
  { Icon: Flame, title: 'Daily study streak', text: 'The app counts the days you practice in a row, so it is easier to keep going.' },
  { Icon: Bookmark, title: 'Bookmarked questions', text: 'Save the questions you keep missing and come back to them later.' },
  { Icon: BarChart3, title: 'Track progress', text: 'See your score history and know when you are ready for the real test.' },
  { Icon: Download, title: 'Offline access', text: 'Practice anywhere. Tests and flashcards are available offline once downloaded.' },
];

const STATS = [
  { value: APP_QUESTIONS, label: 'Practice questions' },
  { value: APP_TESTS, label: 'Practice tests' },
  { value: APP_LANGUAGES, label: 'Languages' },
];

function AppStoreBadge({ className = '' }: { className?: string }) {
  return (
    <a
      href={APP_STORE_URL}
      target="_blank"
      rel="noopener noreferrer"
      className={`inline-block hover:opacity-80 transition-opacity ${className}`}
    >
      <Image
        src="/images/app-store-badge.svg"
        alt="Download on the App Store"
        width={240}
        height={72}
        className="w-[200px] md:w-[240px] h-auto"
      />
    </a>
  );
}

export default function MobileAppPage() {
  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      {/* Hero */}
      <section className="bg-dmv-950 text-white overflow-hidden">
        <div className="container mx-auto px-4 py-12 md:py-16">
          <div className="flex flex-col md:flex-row items-center justify-between gap-10 max-w-6xl mx-auto">
            <div className="flex-1 flex flex-col items-center md:items-start text-center md:text-left gap-5">
              <span className="inline-block bg-dmv-100 text-dmv-950 text-xs font-bold px-3 py-1.5 rounded-full">
                Now available on iOS
              </span>
              <h1 className="text-4xl sm:text-5xl lg:text-6xl font-extrabold tracking-tight leading-[1.08]">
                DMV Practice Tests: CA Exam
              </h1>
              <p className="text-lg md:text-xl text-dmv-100 max-w-xl leading-relaxed">
                Practice for your California DMV written test on your iPhone, with practice tests, flashcards, and study guides.
              </p>
              <div className="flex items-center gap-5">
                <AppStoreBadge />
                <div className="hidden md:block text-center">
                  <Image src={APP_QR_IMAGE} alt="QR code for DMV Practice Tests: CA Exam on the App Store" width={84} height={84} className="rounded-lg bg-white p-1" />
                  <p className="text-xs text-dmv-200 mt-1">Scan with your iPhone</p>
                </div>
              </div>
              <p className="text-sm text-dmv-200">
                Free, with no subscription. iOS {APP_MIN_IOS} or later.{' '}
                <Link href="/practice-test" className="text-white underline">
                  Or practice on the web
                </Link>
              </p>
            </div>

            <div className="flex-shrink-0 w-56 md:w-72">
              <Image
                src="/images/screenshot1.jpg"
                alt="DMV Practice Tests: CA Exam app screenshot"
                width={320}
                height={640}
                className="rounded-[2.5rem] shadow-2xl w-full h-auto"
                priority
              />
            </div>
          </div>
        </div>
      </section>

      <main className="container mx-auto px-4 py-10 md:py-12 max-w-6xl flex flex-col gap-10 md:gap-12">
        <section>
          <SectionHeading title="What is in the app" className="mb-5" />
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
            {FEATURES.map(({ Icon, title, text }) => (
              <div key={title} className="bg-white rounded-2xl border border-gray-200 p-5 flex items-start gap-3.5">
                <span className="flex-shrink-0 w-11 h-11 rounded-xl bg-dmv-100 text-dmv-700 flex items-center justify-center">
                  <Icon className="w-5 h-5" aria-hidden="true" />
                </span>
                <div>
                  <h3 className="text-lg font-bold text-gray-900">{title}</h3>
                  <p className="text-[15px] text-gray-600 leading-relaxed mt-1">{text}</p>
                </div>
              </div>
            ))}
          </div>
        </section>

        <section className="bg-dmv-950 rounded-3xl p-5 md:p-6 grid grid-cols-1 sm:grid-cols-3 gap-3 md:gap-4">
          {STATS.map((stat) => (
            <div key={stat.label} className="bg-white/5 border border-white/10 rounded-2xl p-4 md:p-5">
              <div className="text-3xl md:text-4xl font-extrabold text-white">{stat.value}</div>
              <div className="text-sm text-dmv-200 mt-1">{stat.label}</div>
            </div>
          ))}
        </section>

        <section className="bg-white border-2 border-primary rounded-3xl p-6 md:p-8 flex flex-col md:flex-row md:items-center justify-between gap-5">
          <div>
            <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900">Ready to pass your DMV test?</h2>
            <p className="text-gray-600 mt-2">
              Download the app and practice on your iPhone. Also available on the web:{' '}
              <Link href="/practice-test" className="text-dmv-700 font-bold hover:underline">
                practice tests online
              </Link>
              .
            </p>
          </div>
          <AppStoreBadge className="flex-shrink-0" />
        </section>
      </main>

      <Footer />
      <CookieBanner />
    </div>
  );
}
