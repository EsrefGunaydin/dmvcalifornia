import Link from 'next/link';
import Image from 'next/image';
import Header from '../components/Header';
import Footer from '../components/Footer';
import CookieBanner from '../components/CookieBanner';
import AppPromotion from '../components/AppPromotion';
import SiteActivityBadge from '../components/SiteActivityBadge';
import DailyChallengeBanner from '../components/DailyChallengeBanner';
import blogPostsData from '../data/blog_posts.json';
import quizzesData from '../data/quizzes.json';
import turkishQuizzesData from '../data/turkish-quizzes.json';
import chineseQuizzesData from '../data/chinese-quizzes.json';
import spanishSignTestData from '../data/spanish-sign-test.json';
import turkishSignTestData from '../data/turkish-sign-test.json';
import arabicQuizzesData from '../data/arabic-quizzes.json';
import armenianQuizzesData from '../data/armenian-quizzes.json';
import farsiQuizzesData from '../data/farsi-quizzes.json';
import punjabiQuizzesData from '../data/punjabi-quizzes.json';
import russianQuizzesData from '../data/russian-quizzes.json';
import tagalogQuizzesData from '../data/tagalog-quizzes.json';
import vietnameseQuizzesData from '../data/vietnamese-quizzes.json';
import motorcycleQuizzesData from '../data/motorcycle-quizzes.json';
import commercialQuizzesData from '../data/commercial-quizzes.json';
import hiQuizzesData from '../data/hi-quizzes.json';
import koQuizzesData from '../data/ko-quizzes.json';
import roadSignsTestData from '../data/road-signs-test.json';
import { PRACTICE_TEST_HUBS, SITE_URL } from '@/lib/language-alternates';
import {
  TriangleAlert, ClipboardList, BookOpen, Timer, Flame, DollarSign, Car, Calculator,
  MapPin, GraduationCap, UserCheck, Accessibility, Shield, Gauge, Truck, Anchor, Bike,
  Navigation, ChevronRight, Layers, ArrowRight, Sparkles, FileQuestion, Target, Languages,
} from 'lucide-react';

// Each language's practice-test page (URLs come from the hreflang cluster)
const LANGUAGES = [
  { lang: 'en', label: 'English' },
  { lang: 'es', label: 'Español' },
  { lang: 'zh', label: '中文' },
  { lang: 'vi', label: 'Tiếng Việt' },
  { lang: 'ko', label: '한국어' },
  { lang: 'tl', label: 'Tagalog' },
  { lang: 'ru', label: 'Русский' },
  { lang: 'hy', label: 'Հայերեն' },
  { lang: 'fa', label: 'فارسی' },
  { lang: 'ar', label: 'العربية' },
  { lang: 'pa', label: 'ਪੰਜਾਬੀ' },
  { lang: 'hi', label: 'हिन्दी' },
  { lang: 'tr', label: 'Türkçe' },
];

export default function Home() {
  // Aggregate every quiz source so the homepage stats stay in sync with the grid
  const multiQuizSources = [
    quizzesData,
    chineseQuizzesData,
    turkishQuizzesData,
    arabicQuizzesData,
    armenianQuizzesData,
    farsiQuizzesData,
    punjabiQuizzesData,
    russianQuizzesData,
    tagalogQuizzesData,
    vietnameseQuizzesData,
    motorcycleQuizzesData,
    commercialQuizzesData,
    hiQuizzesData,
    koQuizzesData,
  ];
  const singleQuizSources = [spanishSignTestData, turkishSignTestData];

  const totalQuestions =
    multiQuizSources.reduce(
      (sum, src) => sum + src.quizzes.reduce((s, q) => s + q.questions.length, 0),
      0,
    ) +
    singleQuizSources.reduce((sum, src) => sum + src.quiz.questions.length, 0) +
    roadSignsTestData.questions.length;

  const totalTests =
    multiQuizSources.reduce((sum, src) => sum + src.quizzes.length, 0) +
    singleQuizSources.length + 1;

  const yearsServing = new Date().getFullYear() - 2017;
  const totalBlogPosts = blogPostsData.posts.length;

  const questionCount = (slug: string) =>
    quizzesData.quizzes.find((q) => q.slug === slug)?.questions.length ?? 0;

  const homeTests = [
    {
      href: '/practice-test/california-dmv-practice-test-2026',
      Icon: FileQuestion,
      title: 'DMV Practice Test 2026',
      desc: 'Signs, right-of-way, parking and speed limits. The order changes every time.',
      meta: `${questionCount('california-dmv-practice-test-2026')} questions`,
    },
    {
      href: '/practice-test/dmv-simulation-test-1',
      Icon: Target,
      title: 'DMV Simulation Test #1',
      desc: 'A full-length run. You need 83% to pass, so 38 right answers.',
      meta: `${questionCount('dmv-simulation-test-1')} questions`,
    },
    {
      href: '/practice-test/flashcards',
      Icon: Layers,
      title: 'Flashcards',
      desc: 'Flip through the rules at your own pace.',
      meta: '72 cards in 5 sets',
    },
  ];

  return (
    <div className="min-h-screen bg-gradient-to-b from-white to-gray-50">
      <Header />

      {/* Hero Section - Full Width. The photo is a next/image with `priority`
          so it is preloaded and served at the right size per viewport (it is
          the homepage LCP element). */}
      <section className="relative w-full overflow-hidden text-center">
        <Image
          src="/images/hero-highway.webp"
          alt=""
          fill
          priority
          sizes="100vw"
          className="object-cover object-[center_40%]"
        />
        {/* Light wash so the dark text stays readable. Heavier on phones,
            where the tall crop puts text over the asphalt instead of the sky. */}
        <div
          aria-hidden="true"
          className="absolute inset-0 bg-gradient-to-b from-white/80 via-white/65 to-white/30 md:from-white/50 md:via-white/25 md:to-transparent"
        />

        {/* Content */}
        <div className="relative z-10 container mx-auto px-4 py-12 md:py-16 lg:py-20">
          <div className="flex flex-col md:flex-row items-center justify-center gap-8 lg:gap-12 max-w-6xl mx-auto">
            {/* DMV seal - left side on desktop */}
            <div className="flex-shrink-0 hidden md:block">
              <Image
                src="/images/hero-dmv-seal.webp"
                alt="California DMV seal"
                width={240}
                height={240}
                className="w-40 lg:w-56 xl:w-60 h-auto drop-shadow-[0_12px_24px_rgba(15,37,87,0.35)]"
                priority
              />
            </div>

            {/* Main Content */}
            <div className="flex-1 max-w-2xl">
              <p className="inline-flex items-center gap-2 bg-white/85 backdrop-blur-sm border border-white text-gray-800 text-xs sm:text-sm font-semibold px-3 sm:px-4 py-1.5 rounded-full shadow-sm mb-5">
                <Sparkles className="w-4 h-4 text-amber-500 flex-shrink-0" />
                Free California DMV practice tests, no signup
              </p>
              <h1 className="text-4xl sm:text-5xl lg:text-6xl font-extrabold tracking-tight text-gray-900 leading-[1.08] mb-5">
                Pass Your California DMV Test{' '}
                <span className="text-primary whitespace-nowrap">First Try</span>
              </h1>
              <p className="text-lg md:text-xl text-gray-800 mb-8 max-w-xl mx-auto">
                Master your California driving knowledge with interactive quizzes, practice tests, and comprehensive study guides.
              </p>
              <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
                <Link
                  href="/practice-test"
                  className="inline-flex items-center gap-2 bg-primary hover:bg-primary-600 border-2 border-primary-300 text-white font-bold py-4 px-8 rounded-xl text-lg transition-colors shadow-lg shadow-primary/30 whitespace-nowrap"
                >
                  Start Practice Test <ArrowRight className="w-5 h-5 flex-shrink-0" />
                </Link>
                <DailyChallengeBanner variant="hero" />
              </div>
              <div className="mt-6">
                <SiteActivityBadge />
              </div>
            </div>

            {/* Success seal - right side on desktop */}
            <div className="flex-shrink-0 hidden md:block">
              <Image
                src="/images/hero-success-seal-study-hard.webp"
                alt="100% success seal: study hard"
                width={240}
                height={240}
                className="w-40 lg:w-56 xl:w-60 h-auto drop-shadow-[0_12px_24px_rgba(15,37,87,0.35)]"
                priority
              />
            </div>
          </div>
        </div>
      </section>

      {/* Practice tests + languages: first thing after the hero */}
      <section aria-labelledby="home-tests" className="container mx-auto px-4 pt-8 md:pt-12 pb-8 md:pb-10">
        <div className="text-center mb-5 md:mb-8">
          <h2 id="home-tests" className="text-2xl md:text-4xl font-bold text-gray-900 mb-2">
            California DMV practice tests
          </h2>
          <p className="text-gray-600 md:text-lg max-w-2xl mx-auto">
            Pick a test and see the right answer, with an explanation, after every question.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-3 md:gap-5">
          {homeTests.map(({ href, Icon: TestIcon, title, desc, meta }) => (
            <Link
              key={href}
              href={href}
              className="group bg-white rounded-xl shadow hover:shadow-lg transition-shadow border border-gray-200 hover:border-primary p-4 md:p-6 flex items-start gap-3 md:gap-4"
            >
              <span className="flex-shrink-0 w-11 h-11 rounded-xl bg-primary/10 group-hover:bg-primary/20 transition-colors flex items-center justify-center">
                <TestIcon className="w-5 h-5 text-primary" />
              </span>
              <div className="flex-1 min-w-0">
                <h3 className="md:text-lg font-bold text-gray-900 group-hover:text-primary transition-colors">{title}</h3>
                <p className="text-sm text-gray-600 mt-0.5">{desc}</p>
                <p className="text-sm font-semibold text-gray-700 mt-1.5">{meta}</p>
              </div>
              <ChevronRight className="w-5 h-5 text-primary flex-shrink-0 self-center" aria-hidden="true" />
            </Link>
          ))}
        </div>

        <div className="flex flex-col sm:flex-row items-center justify-center gap-3 sm:gap-6 mt-5 md:mt-7">
          <Link
            href="/california-dmv-practice-test"
            className="inline-block bg-dmv-600 text-white font-bold px-6 py-3 rounded-lg shadow hover:bg-dmv-700 transition-colors"
          >
            California DMV practice test hub →
          </Link>
          <Link href="/practice-test" className="text-primary-700 font-semibold hover:underline py-2">
            View all practice tests →
          </Link>
        </div>

        <div className="mt-7 md:mt-10 text-center">
          <h3 className="font-bold text-gray-900 mb-3">Practice in your language</h3>
          <ul className="flex flex-wrap justify-center gap-2">
            {LANGUAGES.map(({ lang, label }) => (
              <li key={lang}>
                <Link
                  href={PRACTICE_TEST_HUBS[lang].replace(SITE_URL, '')}
                  lang={lang}
                  className="inline-flex items-center min-h-[44px] px-4 lg:px-3.5 rounded-full bg-white border border-gray-300 text-gray-900 font-semibold text-sm hover:border-dmv-600 hover:text-dmv-700 transition-colors"
                >
                  {label}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      </section>

      {/* Trust + Stats: full-width navy band */}
      <section className="bg-gradient-to-r from-dmv-950 via-[#17346f] to-dmv-950 shadow-lg">
        <div className="container mx-auto px-4 sm:px-6 py-6 md:py-8">
          <div className="flex flex-col lg:flex-row items-center lg:items-stretch gap-6 lg:gap-8">
            {/* Left: tagline */}
            <div className="lg:w-56 flex-shrink-0 text-center lg:text-left lg:self-center">
              <p className="text-dmv-200 text-xs font-semibold uppercase tracking-widest mb-2">California DMV</p>
              <h2 className="text-xl font-extrabold text-white leading-snug mb-2">
                Trusted by 180,000+ California drivers
              </h2>
              <p className="text-dmv-200 text-sm">{yearsServing} years helping people pass on the first try</p>
            </div>

            {/* Divider */}
            <div className="hidden lg:block w-px bg-white/15" />

            {/* Stats */}
            <div className="flex-1 w-full grid grid-cols-2 xl:grid-cols-4 gap-3 sm:gap-4">
              {[
                { Icon: FileQuestion, value: `${totalQuestions.toLocaleString()}+`, label: 'Practice Questions' },
                { Icon: Target, value: `${totalTests}+`, label: 'Practice Tests', href: '/practice-test' },
                { Icon: Languages, value: '13', label: 'Languages' },
                { Icon: BookOpen, value: `${totalBlogPosts}+`, label: 'Blog Articles', href: '/blog' },
              ].map(({ Icon: StatIcon, value, label, href }) => (
                <div
                  key={label}
                  className="flex items-center gap-3 sm:gap-4 rounded-2xl bg-white/[0.06] border border-white/10 px-3 py-3 sm:px-5 sm:py-5 text-left"
                >
                  <div className="flex-shrink-0 w-9 h-9 sm:w-12 sm:h-12 rounded-xl bg-dmv-500/25 flex items-center justify-center">
                    <StatIcon className="w-5 h-5 sm:w-6 sm:h-6 text-dmv-200" />
                  </div>
                  <div>
                    <div className="text-2xl sm:text-4xl font-extrabold text-white leading-none">{value}</div>
                    <div className="text-dmv-200 text-xs sm:text-sm mt-1 sm:mt-1.5">
                      {href ? (
                        <Link href={href} className="hover:text-white transition-colors">{label}</Link>
                      ) : (
                        label
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>

      <main id="main-content" className="container mx-auto px-4 py-8">

        {/* App + Game — side by side */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 md:gap-5 mb-10 md:mb-12">
          <AppPromotion variant="banner" className="h-full" />
          <Link href="/intersection" className="group h-full">
            <div className="relative overflow-hidden rounded-xl shadow-lg hover:shadow-xl transition-shadow bg-gradient-to-br from-slate-800 via-slate-700 to-slate-800 border-2 border-slate-600 h-full">
              <div className="relative z-10 flex flex-wrap sm:flex-nowrap items-center gap-4 sm:gap-5 p-5 sm:p-6 h-full">
                <div className="flex-shrink-0 w-14 h-14 rounded-2xl bg-white/10 flex items-center justify-center">
                  <Navigation className="w-7 h-7 text-white" />
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2 mb-1.5">
                    <span className="bg-primary text-white text-xs font-bold px-2.5 py-1 rounded-full">NEW</span>
                    <span className="text-amber-300 text-xs font-semibold uppercase tracking-wide">Free Game</span>
                  </div>
                  <h2 className="text-lg font-bold text-white mb-1">Intersection: Who Goes First?</h2>
                  <p className="text-slate-300 text-sm">Master right-of-way with 10 hand-built puzzles.</p>
                </div>
                <div className="w-full sm:w-auto flex-shrink-0">
                  <span className="block sm:inline-block text-center bg-primary group-hover:opacity-90 text-white font-bold py-2.5 px-5 rounded-lg transition-opacity shadow-md whitespace-nowrap">
                    Play Now →
                  </span>
                </div>
              </div>
            </div>
          </Link>
        </div>

        {/* Free DMV Study Tools — surfaces the dedicated study pages so they
            get homepage internal links (discovery + SEO authority). */}
        <div className="mb-10 md:mb-12">
          <div className="text-center mb-5 md:mb-8">
            <h2 className="text-2xl md:text-4xl font-bold text-gray-900 mb-2">
              Free DMV study tools
            </h2>
            <p className="text-gray-600 max-w-2xl mx-auto">
              Road signs, a one-page cheat sheet, a full study plan and more. All free, no signup.
            </p>
          </div>
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 md:gap-5">
            {[
              { href: '/california-dmv-road-signs-test', Icon: TriangleAlert, title: 'Road Signs Test', desc: 'Drill all 38 California road signs with real images and instant answers.' },
              { href: '/california-dmv-cheat-sheet', Icon: ClipboardList, title: 'DMV Cheat Sheet', desc: 'BAC, curb colors, speed limits and the other numbers to know, on one page.' },
              { href: '/california-dmv-test-study-guide', Icon: BookOpen, title: 'Study Guide', desc: 'A simple 7-step plan from the handbook all the way to test day.' },
              { href: '/california-dmv-marathon-test', Icon: Timer, title: 'Marathon Test', desc: 'Every question in one run. Miss one and it comes back until you get it right.' },
              { href: '/20-hardest-dmv-written-test-questions', Icon: Flame, title: '20 Hardest Questions', desc: "The trickiest, most-missed questions, explained so they can't surprise you." },
              { href: '/california-dmv-fees', Icon: DollarSign, title: 'DMV Fees', desc: "What you'll actually pay for a license, renewal, REAL ID or registration." },
              { href: '/california-dmv-vehicle-registration', Icon: Car, title: 'Vehicle Registration', desc: 'How to register a new purchase or renew, fees, smog rules, and late penalties.' },
              { href: '/california-dmv-fee-calculator', Icon: Calculator, title: 'Fee Calculator', desc: 'Estimate your registration renewal or new-purchase fee in seconds.' },
            ].map(({ href, Icon: ToolIcon, title, desc }) => (
              <Link
                key={href}
                href={href}
                className="group bg-white rounded-xl shadow hover:shadow-lg transition-shadow border border-gray-200 hover:border-primary p-3.5 md:p-5 flex items-center md:items-start gap-3 md:gap-4"
              >
                <div className="flex-shrink-0 w-9 h-9 md:w-11 md:h-11 rounded-xl bg-primary/10 group-hover:bg-primary/20 transition-colors flex items-center justify-center">
                  <ToolIcon className="w-5 h-5 text-primary" />
                </div>
                <div className="min-w-0">
                  <h3 className="text-sm md:text-lg leading-snug font-bold text-gray-900 group-hover:text-primary transition-colors md:mb-1">
                    {title}
                  </h3>
                  <p className="hidden md:block text-sm text-gray-600">{desc}</p>
                </div>
              </Link>
            ))}
          </div>
          <div className="text-center mt-6">
            <Link href="/california-dmv-test-study-guide" className="text-primary font-semibold hover:underline">
              See the full study plan →
            </Link>
          </div>
        </div>

        {/* Specialized Driver Guides */}
        <div className="mb-10 md:mb-12">
          <div className="text-center mb-5 md:mb-8">
            <h2 className="text-2xl md:text-4xl font-bold text-gray-900 mb-2">
              Driver guides
            </h2>
            <p className="text-gray-600 md:text-lg max-w-2xl mx-auto">
              Guides for teens, seniors, veterans, truck drivers and anyone else with their own DMV rules.
            </p>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-3 gap-3 md:gap-4 max-w-5xl mx-auto">
            {[
              { href: '/new-to-california-driver-guide-2026', Icon: MapPin, title: 'New to California', desc: '10-day license + 20-day registration rules' },
              { href: '/california-teen-driver-complete-guide-2026', Icon: GraduationCap, title: 'Teen Drivers', desc: "From learner's permit to provisional license" },
              { href: '/california-senior-driver-license-guide-2026', Icon: UserCheck, title: 'Senior Drivers', desc: 'In-person renewal at 70+ and re-examination' },
              { href: '/california-disabled-driver-license-guide-2026', Icon: Accessibility, title: 'People With Disabilities', desc: 'DP placards, plates, adaptive equipment' },
              { href: '/california-veterans-active-military-dmv-guide-2026', Icon: Shield, title: 'Veterans & Active Military', desc: 'Designation, plates, SCRA extensions' },
              { href: '/california-motorcycle-license-class-m-guide-2026', Icon: Gauge, title: 'Motorcyclists', desc: 'Class M1, CMSP, helmet and lane-splitting law' },
              { href: '/california-truck-driver-cdl-guide-2026', Icon: Truck, title: 'Truck Drivers (CDL)', desc: 'Class A/B/C, ELDT, DOT physical, endorsements' },
              { href: '/california-boat-vessel-owner-guide-2026', Icon: Anchor, title: 'Boat & Vessel Owners', desc: 'California Boater Card, registration, BUI' },
              { href: '/california-bicyclist-pedestrian-safety-guide-2026', Icon: Bike, title: 'Bicyclists & Pedestrians', desc: 'Bike laws, e-bike classes, Daylighting Law' },
            ].map(({ href, Icon: GuideIcon, title, desc }) => (
              <Link
                key={href}
                href={href}
                className="group flex items-center md:items-start gap-3 md:gap-4 bg-white border-2 border-gray-100 hover:border-primary/40 rounded-xl p-3 md:p-5 shadow-sm hover:shadow-lg transition-all last:col-span-2 md:last:col-span-1"
              >
                <div className="flex-shrink-0 w-9 h-9 rounded-lg bg-gray-100 group-hover:bg-primary/10 transition-colors flex items-center justify-center">
                  <GuideIcon className="w-4 h-4 text-gray-500 group-hover:text-primary transition-colors" />
                </div>
                <div className="flex-1 min-w-0">
                  <h3 className="text-sm md:text-base leading-snug font-bold text-gray-900 group-hover:text-primary transition-colors md:mb-1">
                    {title}
                  </h3>
                  <p className="hidden md:block text-sm text-gray-600 line-clamp-2">{desc}</p>
                </div>
                <ChevronRight className="hidden md:block w-4 h-4 text-primary flex-shrink-0 group-hover:translate-x-1 transition-transform mt-0.5" />
              </Link>
            ))}
          </div>
        </div>
      </main>

      <Footer />
      <CookieBanner />
    </div>
  );
}
