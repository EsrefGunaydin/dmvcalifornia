import Link from 'next/link';
import Image from 'next/image';
import Header from '@/components/Header';
import Footer from '@/components/Footer';
import CookieBanner from '@/components/CookieBanner';
import PracticeTestsContent from '@/components/PracticeTestsContent';
import {
  TriangleAlert, ClipboardList, Wine, SquareParking, Gauge,
  Flame, BookOpen, CreditCard, Layers, Navigation, Globe, Zap, RotateCcw,   UserCheck, MapPin, GraduationCap, Accessibility, Shield, Anchor, Bike, ArrowRight,
} from 'lucide-react';
import DailyChallengeBanner from '@/components/DailyChallengeBanner';
import SiteActivityBadge from '@/components/SiteActivityBadge';
import ReviewMistakesStrip from '@/components/ReviewMistakesStrip';
import { SectionHeading, IconCard, card, tag } from '@/components/landing/ui';
import { getAllFixedQuizzes } from '@/lib/allQuizzes';
import { languageAlternates } from '@/lib/language-alternates';

export const metadata = {
  alternates: languageAlternates('en'),
  title: 'California DMV Practice Tests',
  description: 'Free California DMV practice tests in English, Spanish, Turkish and Chinese. Test your knowledge with real DMV questions and prepare for your permit test.',
};

const LANGUAGE_HUBS = [
  { label: 'English', href: '/california-dmv-practice-test', lang: 'en' },
  { label: 'Español', href: '/california-dmv-practice-test-espanol', lang: 'es' },
  { label: '中文', href: '/california-dmv-practice-test-chinese', lang: 'zh' },
  { label: 'Tiếng Việt', href: '/california-dmv-practice-test-vietnamese', lang: 'vi' },
  { label: '한국어', href: '/california-dmv-practice-test-korean', lang: 'ko' },
  { label: 'Tagalog', href: '/california-dmv-practice-test-tagalog', lang: 'tl' },
  { label: 'Русский', href: '/california-dmv-practice-test-russian', lang: 'ru' },
  { label: 'Հայերեն', href: '/california-dmv-practice-test-armenian', lang: 'hy' },
  { label: 'فارسی', href: '/california-dmv-practice-test-farsi', lang: 'fa' },
  { label: 'العربية', href: '/california-dmv-practice-test-arabic', lang: 'ar' },
  { label: 'ਪੰਜਾਬੀ', href: '/california-dmv-practice-test-punjabi', lang: 'pa' },
  { label: 'हिन्दी', href: '/california-dmv-practice-test-hindi', lang: 'hi' },
  { label: 'Türkçe', href: '/california-dmv-practice-test-turkish', lang: 'tr' },
];

const GROUPS = [
  {
    title: 'Practice by topic',
    sub: 'Short tests on single parts of the handbook.',
    tone: 'blue' as const,
    items: [
      { href: '/california-dmv-road-signs-test', Icon: TriangleAlert, title: 'Road Signs Test', desc: 'Identify real California signs with instant answers.' },
      { href: '/california-dmv-parking-test', Icon: SquareParking, title: 'Parking Test', desc: 'Curb colors and parking on hills, made simple.' },
      { href: '/california-dmv-speed-limit-test', Icon: Gauge, title: 'Speed Limits Test', desc: 'Every California limit and the Basic Speed Law.' },
      { href: '/california-dmv-drug-and-alcohol-test', Icon: Wine, title: 'Drug & Alcohol Test', desc: 'BAC limits, implied consent, and DUI penalties.' },
    ],
  },
  {
    title: 'Test modes',
    sub: 'Different ways to drill the same question pool.',
    tone: 'orange' as const,
    items: [
      { href: '/20-hardest-dmv-written-test-questions', Icon: Flame, title: '20 Hardest Questions', desc: 'Ranked easiest to hardest, with why people miss each one.' },
      { href: '/california-dmv-marathon-test', Icon: Layers, title: 'Marathon Test', desc: 'Every question in one run until you master them all.' },
      { href: '/california-dmv-blitz-test', Icon: Zap, title: 'Blitz Test', desc: '20 questions, 15 seconds each. Answer fast for bonus points.' },
      { href: '/practice-test/wrong-answers', Icon: RotateCcw, title: 'Review Your Mistakes', desc: 'Retry every question you got wrong across all tests.' },
    ],
  },
  {
    title: 'Study aids',
    sub: 'Read first, then test yourself.',
    tone: 'green' as const,
    items: [
      { href: '/california-dmv-cheat-sheet', Icon: ClipboardList, title: 'DMV Cheat Sheet', desc: 'Every fact the written test asks, on one page.' },
      { href: '/california-dmv-test-study-guide', Icon: BookOpen, title: 'Study Guide', desc: 'A 7-step plan from handbook to full marathon.' },
      { href: '/california-dmv-fees', Icon: CreditCard, title: 'DMV Fees', desc: 'License, REAL ID, and registration costs for 2026.' },
      { href: '/california-dmv-practice-test-for-seniors', Icon: UserCheck, title: 'Senior Drivers', desc: 'Renewal rules, vision tests, and re-examination for drivers 70+.' },
    ],
  },
];

export default function PracticeTestsPage() {
  // New York (and any future non-California state) quizzes live in the same
  // pool but don't belong under this California-branded index/category list.
  const quizzes = getAllFixedQuizzes().filter((q) => !q.category.startsWith('New York DMV'));
  const featured = quizzes.find((q) => q.slug === 'california-dmv-practice-test-2026') ?? quizzes[0];

  return (
    <>
      <Header />

      <main className="min-h-screen bg-gray-50">
        {/* Hero: same highway photo as the homepage, with a start action */}
        <section className="relative w-full overflow-hidden text-center">
          <Image
            src="/images/hero-highway.webp"
            alt=""
            fill
            priority
            sizes="100vw"
            className="object-cover object-[center_40%]"
          />
          <div
            aria-hidden="true"
            className="absolute inset-0 bg-gradient-to-b from-white/85 via-white/70 to-white/40 md:from-white/75 md:via-white/55 md:to-white/25"
          />
          <div className="relative z-10 container mx-auto px-4 py-12 md:py-16">
            <div className="max-w-3xl mx-auto flex flex-col items-center gap-5">
              <p className="inline-flex items-center gap-2 bg-white/90 border border-white text-gray-800 text-xs sm:text-sm font-semibold px-4 py-1.5 rounded-full shadow-sm">
                Free, no signup, {LANGUAGE_HUBS.length} languages
              </p>
              <h1 className="text-4xl sm:text-5xl lg:text-6xl font-extrabold tracking-tight text-gray-900 leading-[1.08]">
                California DMV Practice Tests
              </h1>
              <p className="text-lg md:text-xl text-gray-800 max-w-2xl">
                Test your knowledge with real DMV questions. Practice as many times as you need to pass your permit test with confidence.
              </p>
              <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
                <Link
                  href={`/practice-test/${featured.slug}`}
                  className="inline-flex items-center gap-2 bg-primary hover:bg-primary-600 border-2 border-primary-300 text-white font-bold py-4 px-8 rounded-xl text-lg transition-colors shadow-lg shadow-primary/30 whitespace-nowrap"
                >
                  Start a full practice test <ArrowRight className="w-5 h-5 flex-shrink-0" />
                </Link>
                <DailyChallengeBanner variant="hero" />
              </div>
              <ul className="flex flex-wrap justify-center gap-2 text-xs sm:text-sm font-semibold text-gray-800">
                <li className="bg-white/90 rounded-full px-3.5 py-2">Adults: 36 questions, 30 to pass</li>
                <li className="bg-white/90 rounded-full px-3.5 py-2">Under 18: 46 questions, 38 to pass</li>
              </ul>
              <SiteActivityBadge />
            </div>
          </div>
        </section>

        <div className="container mx-auto px-4">
          <div className="max-w-6xl mx-auto flex flex-col gap-10 pt-10">

            {/* Start here: the three most direct ways in */}
            <section>
              <SectionHeading title="Start here" className="mb-4" />
              <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                <Link href={`/practice-test/${featured.slug}`} className="flex flex-col gap-3 bg-white rounded-2xl border-2 border-primary p-6 hover:shadow-md transition-shadow">
                  <span className={`${tag} bg-primary-100 text-primary-800 self-start`}>Exam format</span>
                  <h3 className="text-xl font-extrabold text-gray-900">Full practice test</h3>
                  <p className="text-gray-600 text-[15px] leading-relaxed">
                    {featured.questions.length} questions covering road signs, right-of-way, parking, speed limits, and safe driving.
                  </p>
                  <span className="mt-auto font-bold text-primary-700 inline-flex items-center gap-1.5">Start the test <ArrowRight className="w-4 h-4" /></span>
                </Link>
                <Link href="/practice-test/simulator/en" className={`${card} flex flex-col gap-3 p-6`}>
                  <span className={`${tag} bg-dmv-100 text-dmv-950 self-start`}>New</span>
                  <h3 className="text-xl font-extrabold text-gray-900">Practice Test Simulator</h3>
                  <p className="text-gray-600 text-[15px] leading-relaxed">A fresh random question set every time, drawn from the full pool.</p>
                  <span className="mt-auto font-bold text-dmv-700 inline-flex items-center gap-1.5">Run the simulator <ArrowRight className="w-4 h-4" /></span>
                </Link>
                <Link href="/practice-test/daily-challenge" className={`${card} flex flex-col gap-3 p-6`}>
                  <span className={`${tag} bg-green-100 text-green-900 self-start`}>Today</span>
                  <h3 className="text-xl font-extrabold text-gray-900">Daily challenge</h3>
                  <p className="text-gray-600 text-[15px] leading-relaxed">10 questions, updates at midnight. Same for everyone.</p>
                  <span className="mt-auto font-bold text-dmv-700 inline-flex items-center gap-1.5">Play today&apos;s set <ArrowRight className="w-4 h-4" /></span>
                </Link>
              </div>
            </section>

            <ReviewMistakesStrip />

            {/* Languages */}
            <section>
              <SectionHeading title="Practice in your language" className="mb-4" />
              <ul className="flex flex-wrap gap-2.5">
                {LANGUAGE_HUBS.map(({ label, href, lang }) => (
                  <li key={href}>
                    <Link
                      href={href}
                      lang={lang}
                      className="inline-flex items-center min-h-[44px] px-4 rounded-full bg-white border border-gray-300 text-gray-900 font-semibold text-[15px] hover:border-dmv-600 hover:text-dmv-700 transition-colors"
                    >
                      {label}
                    </Link>
                  </li>
                ))}
              </ul>
            </section>

            {GROUPS.map((group) => (
              <section key={group.title}>
                <SectionHeading title={group.title} sub={group.sub} className="mb-4" />
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                  {group.items.map(({ href, Icon: CardIcon, title, desc }) => (
                    <IconCard key={href} href={href} tone={group.tone} icon={<CardIcon className="w-5 h-5" />} title={title} desc={desc} />
                  ))}
                </div>
              </section>
            ))}

            {/* Special Interest Driver Guides */}
            <section>
              <SectionHeading
                title="Special interest driver guides"
                sub="Practice tests and DMV rules for specific situations and drivers."
                className="mb-4"
              />
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                {[
                  { href: '/new-to-california-dmv-guide', Icon: MapPin, title: 'New to California', desc: '10-day license transfer and 20-day registration rules.' },
                  { href: '/california-teen-driver-test', Icon: GraduationCap, title: 'Teen Drivers', desc: 'Provisional license rules, from permit to full license.' },
                  { href: '/california-disabled-driver-guide', Icon: Accessibility, title: 'People With Disabilities', desc: 'DP placards, plates, and adaptive driving rules.' },
                  { href: '/california-veterans-military-dmv-guide', Icon: Shield, title: 'Veterans & Active Military', desc: 'Veteran designation, SCRA extensions, and DV plates.' },
                  { href: '/california-boater-card-test', Icon: Anchor, title: 'Boat & Vessel Owners', desc: 'California Boater Card, registration, and BUI law.' },
                  { href: '/california-bicyclist-pedestrian-guide', Icon: Bike, title: 'Bicyclists & Pedestrians', desc: 'E-bike classes, the Daylighting Law, and right-of-way.' },
                ].map(({ href, Icon: CardIcon, title, desc }) => (
                  <IconCard key={href} href={href} icon={<CardIcon className="w-5 h-5" />} title={title} desc={desc} />
                ))}
              </div>
            </section>
          </div>
        </div>

        {/* Quiz Cards */}
        <section className="container mx-auto px-4 py-12">
          <div className="max-w-6xl mx-auto">
            <PracticeTestsContent
              // Counts only: passing the questions put every one of them into this page
              quizzes={quizzes.map(({ questions, ...q }) => ({ ...q, questionCount: questions.length }))}
            />

            {/* Special Features */}
            <div className="mt-16 mb-8">
              <h2 className="text-3xl font-bold text-gray-900 mb-2 text-center">
                Special Study Tools
              </h2>
              <p className="text-gray-600 text-center mb-8">
                Additional ways to study beyond the practice tests
              </p>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-12 max-w-5xl mx-auto">
            {/* Flashcards Card */}
            <Link
              href="/practice-test/flashcards"
              className="bg-gradient-to-br from-purple-50 to-white border-2 border-purple-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                {/* Category Badge */}
                <div className="mb-4 flex items-center gap-2">
                  <span className="bg-purple-100 text-purple-700 px-3 py-1 rounded-full text-sm font-medium">
                    Study Tool
                  </span>
                  <Layers className="w-5 h-5 text-purple-500" />
                </div>

                {/* Title */}
                <h2 className="text-2xl font-bold text-gray-900 mb-3 group-hover:text-purple-600 transition-colors">
                  Interactive Flashcards
                </h2>

                {/* Description */}
                <p className="text-gray-600 mb-4 line-clamp-2">
                  Study with interactive flashcards. Master 72 essential DMV questions at your own pace.
                </p>

                {/* Stats */}
                <div className="flex flex-wrap gap-4 mb-4">
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                    </svg>
                    <span>72 Cards</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
                    </svg>
                    <span>5 Study Sets</span>
                  </div>
                </div>

                {/* CTA Button */}
                <div className="flex items-center justify-between pt-4 border-t border-purple-200">
                  <span className="text-purple-600 font-semibold group-hover:underline">
                    Start Studying
                  </span>
                  <svg className="w-5 h-5 text-purple-600 group-hover:translate-x-1 transition-transform" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                  </svg>
                </div>
              </div>
            </Link>

            {/* Intersection puzzle game card */}
            <Link
              href="/intersection"
              className="bg-gradient-to-br from-red-50 to-white border-2 border-red-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                <div className="mb-4 flex items-center gap-2">
                  <span className="bg-red-100 text-red-700 px-3 py-1 rounded-full text-sm font-medium">
                    New Game
                  </span>
                  <Navigation className="w-5 h-5 text-red-500" />
                </div>

                <h2 className="text-2xl font-bold text-gray-900 mb-3 group-hover:text-red-600 transition-colors">
                  Intersection Puzzle
                </h2>

                <p className="text-gray-600 mb-4 line-clamp-2">
                  Tap cars, cyclists and pedestrians in the legal order they may go. Learn right-of-way — the most-missed DMV topic — by solving it.
                </p>

                <div className="flex flex-wrap gap-4 mb-4">
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13 10V3L4 14h7v7l9-11h-7z" />
                    </svg>
                    <span>10 Levels</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.915c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.196-1.538-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.784-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z" />
                    </svg>
                    <span>Earn Stars</span>
                  </div>
                </div>

                <div className="flex items-center justify-between pt-4 border-t border-red-200">
                  <span className="text-red-600 font-semibold group-hover:underline">
                    Play Now
                  </span>
                  <svg className="w-5 h-5 text-red-600 group-hover:translate-x-1 transition-transform" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                  </svg>
                </div>
              </div>
            </Link>

            {/* Multi-language hub card — anchors back up to the Language filter */}
            <Link
              href="#language-filter-anchor"
              className="bg-gradient-to-br from-orange-50 to-white border-2 border-orange-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                <div className="mb-4 flex items-center gap-2">
                  <span className="bg-orange-100 text-orange-700 px-3 py-1 rounded-full text-sm font-medium">
                    Other Languages
                  </span>
                  <Globe className="w-5 h-5 text-orange-500" />
                </div>
                <h2 className="text-2xl font-bold text-gray-900 mb-3 group-hover:text-orange-600 transition-colors">
                  Tests in 10 More Languages
                </h2>
                <p className="text-gray-600 mb-4 line-clamp-2">
                  Practice the California DMV test in Spanish, Turkish, Chinese, Arabic, Armenian, Farsi, Punjabi, Russian, Tagalog and Vietnamese — use the language filter above to find your language.
                </p>
                <div className="flex items-center justify-between pt-4 border-t border-orange-200">
                  <span className="text-orange-600 font-semibold group-hover:underline">
                    Browse by language
                  </span>
                  <svg className="w-5 h-5 text-orange-600 group-hover:translate-x-1 transition-transform" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                  </svg>
                </div>
              </div>
            </Link>
            </div>
          </div>
        </section>

        {/* Info Section */}
        <section className="bg-white py-12">
          <div className="container mx-auto px-4">
            <div className="max-w-4xl mx-auto">
              <h2 className="text-3xl font-bold text-gray-900 mb-6 text-center">
                How to Use Our Practice Tests
              </h2>

              <div className="grid grid-cols-1 md:grid-cols-3 gap-8 mb-12">
                <div className="text-center">
                  <div className="w-16 h-16 bg-primary/10 rounded-full flex items-center justify-center mx-auto mb-4">
                    <span className="text-3xl font-bold text-primary">1</span>
                  </div>
                  <h3 className="text-xl font-bold mb-2">Choose a Test</h3>
                  <p className="text-gray-600">
                    Select from our collection of California DMV practice tests covering different topics.
                  </p>
                </div>

                <div className="text-center">
                  <div className="w-16 h-16 bg-primary/10 rounded-full flex items-center justify-center mx-auto mb-4">
                    <span className="text-3xl font-bold text-primary">2</span>
                  </div>
                  <h3 className="text-xl font-bold mb-2">Answer Questions</h3>
                  <p className="text-gray-600">
                    Work through real DMV questions and get instant feedback on your answers.
                  </p>
                </div>

                <div className="text-center">
                  <div className="w-16 h-16 bg-primary/10 rounded-full flex items-center justify-center mx-auto mb-4">
                    <span className="text-3xl font-bold text-primary">3</span>
                  </div>
                  <h3 className="text-xl font-bold mb-2">Review & Learn</h3>
                  <p className="text-gray-600">
                    Review detailed explanations and see how you compare on the leaderboard.
                  </p>
                </div>
              </div>

              <div className="bg-blue-50 border border-blue-200 rounded-lg p-6">
                <h3 className="text-xl font-bold text-gray-900 mb-3">
                  Tips for Success
                </h3>
                <ul className="space-y-2 text-gray-700">
                  <li className="flex items-start gap-2">
                    <svg className="w-5 h-5 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                    </svg>
                    <span>Take each practice test multiple times until you consistently score above 90%</span>
                  </li>
                  <li className="flex items-start gap-2">
                    <svg className="w-5 h-5 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                    </svg>
                    <span>Read the explanations carefully to understand why each answer is correct</span>
                  </li>
                  <li className="flex items-start gap-2">
                    <svg className="w-5 h-5 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                    </svg>
                    <span>Study the California Driver Handbook alongside these practice tests</span>
                  </li>
                  <li className="flex items-start gap-2">
                    <svg className="w-5 h-5 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                    </svg>
                    <span>Your progress is saved automatically, so you can continue where you left off</span>
                  </li>
                </ul>
              </div>
            </div>
          </div>
        </section>
      </main>

      <Footer />
      <CookieBanner />
    </>
  );
}
