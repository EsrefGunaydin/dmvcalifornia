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
import AdSense from '@/components/AdSense';
import ADSENSE_CONFIG from '@/config/adsense';
import {
  TriangleAlert, ClipboardList, BookOpen, Timer, Flame, DollarSign, Car, Calculator,
  MapPin, GraduationCap, UserCheck, Accessibility, Shield, Gauge, Truck, Anchor, Bike,
  Navigation, ChevronRight, Globe, Layers, ArrowRight, Sparkles, FileQuestion, Target, Languages,
} from 'lucide-react';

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

  // Select 6 featured items (2 simulation tests + interactive flashcards + Spanish + Turkish + Chinese)
  const simulationTests = quizzesData.quizzes.filter(q => q.category === 'Full Simulation Tests').slice(0, 2);
  const featuredTests = [...simulationTests];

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
                src="/images/hero-success-seal.webp"
                alt="100% success seal"
                width={240}
                height={240}
                className="w-40 lg:w-56 xl:w-60 h-auto drop-shadow-[0_12px_24px_rgba(15,37,87,0.35)]"
                priority
              />
            </div>
          </div>
        </div>
      </section>

      {/* Trust + Stats: full-width navy band */}
      <section className="bg-gradient-to-r from-dmv-950 via-[#17346f] to-dmv-950 shadow-lg">
        <div className="container mx-auto px-6 py-8">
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
                  className="flex flex-col sm:flex-row items-center gap-3 sm:gap-4 rounded-2xl bg-white/[0.06] border border-white/10 px-4 py-5 sm:px-5 text-center sm:text-left"
                >
                  <div className="flex-shrink-0 w-12 h-12 rounded-xl bg-dmv-500/25 flex items-center justify-center">
                    <StatIcon className="w-6 h-6 text-dmv-200" />
                  </div>
                  <div>
                    <div className="text-3xl sm:text-4xl font-extrabold text-white leading-none">{value}</div>
                    <div className="text-dmv-200 text-sm mt-1.5">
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

        {/* Testimonials */}
        <div className="mb-12 grid grid-cols-1 xl:grid-cols-4 gap-5 xl:gap-8 items-center">
          <div className="text-center xl:text-left">
            <h2 className="text-2xl md:text-3xl font-bold text-gray-900 mb-2">What our students say</h2>
            <p className="text-gray-600">Trusted by thousands of drivers across California</p>
          </div>
          <div className="xl:col-span-3 grid grid-cols-1 md:grid-cols-3 gap-5">
            {[
              {
                rating: 5,
                text: "passed first try!! honestly the questions on the real test felt so familiar after doing these. the 20 hardest questions section is a must do before your exam",
                name: "Maria G.",
                context: "Los Angeles, CA",
                avatar: "MG",
                color: "bg-orange-100 text-orange-700",
              },
              {
                rating: 4,
                text: "Really helpful for me. English is not my first language so I used the Chinese tests to study. I got 41 correct on the real exam. My only complaint is I wish there were more questions in Chinese but overall very good",
                name: "Wei L.",
                context: "San Francisco, CA · International Student",
                avatar: "WL",
                color: "bg-blue-100 text-blue-700",
              },
              {
                rating: 5,
                text: "ok so i failed TWICE and was so frustrated lol. my coworker told me about this site, i did like 3 full tests and read all the explanations. passed on my 3rd attempt. shouldve found this sooner honestly",
                name: "James T.",
                context: "Sacramento, CA",
                avatar: "JT",
                color: "bg-green-100 text-green-700",
              },
            ].map((r) => (
              <div
                key={r.name}
                className="bg-white border border-gray-100 rounded-2xl shadow-sm hover:shadow-md transition-shadow p-6 flex flex-col gap-4"
              >
                <div className="flex items-center gap-3">
                  <div className={`w-10 h-10 rounded-full flex items-center justify-center text-sm font-bold flex-shrink-0 ${r.color}`}>
                    {r.avatar}
                  </div>
                  <div>
                    <div className="font-bold text-gray-900 text-sm">{r.name}</div>
                    <div className="text-xs text-gray-500">{r.context}</div>
                  </div>
                  <div className="ml-auto text-sm tracking-tight flex-shrink-0 select-none">
                    <span className="text-green-500">{'★'.repeat(r.rating)}</span>
                    <span className="text-gray-200">{'★'.repeat(5 - r.rating)}</span>
                  </div>
                </div>
                <p className="text-gray-700 text-sm leading-relaxed">{r.text}</p>
              </div>
            ))}
          </div>
        </div>

        {/* App + Game — side by side */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-5 mb-12">
          <AppPromotion variant="banner" className="h-full" />
          <Link href="/intersection" className="group h-full">
            <div className="relative overflow-hidden rounded-xl shadow-lg hover:shadow-xl transition-shadow bg-gradient-to-br from-slate-800 via-slate-700 to-slate-800 border-2 border-slate-600 h-full">
              <div className="relative z-10 flex items-center gap-5 px-6 py-6 h-full">
                <div className="flex-shrink-0 w-14 h-14 rounded-2xl bg-white/10 flex items-center justify-center">
                  <Navigation className="w-7 h-7 text-white" />
                </div>
                <div className="flex-1">
                  <div className="flex items-center gap-2 mb-1.5">
                    <span className="bg-primary text-white text-xs font-bold px-2.5 py-1 rounded-full">NEW</span>
                    <span className="text-amber-300 text-xs font-semibold uppercase tracking-wide">Free Game</span>
                  </div>
                  <h2 className="text-lg font-bold text-white mb-1">Intersection — Who Goes First?</h2>
                  <p className="text-slate-300 text-sm">Master right-of-way with 10 hand-built puzzles.</p>
                </div>
                <div className="flex-shrink-0">
                  <span className="inline-block bg-primary group-hover:opacity-90 text-white font-bold py-2.5 px-5 rounded-lg transition-opacity shadow-md whitespace-nowrap">
                    Play Now →
                  </span>
                </div>
              </div>
            </div>
          </Link>
        </div>

        {/* Free DMV Study Tools — surfaces the dedicated study pages so they
            get homepage internal links (discovery + SEO authority). */}
        <div className="mb-12">
          <div className="text-center mb-8">
            <h2 className="text-3xl md:text-4xl font-bold text-gray-900 mb-3">
              Free DMV Study Tools
            </h2>
            <p className="text-gray-600 max-w-2xl mx-auto">
              Everything you need to pass — road signs, a one-page cheat sheet, a full study plan, and more. All free, no signup.
            </p>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
            {[
              { href: '/california-dmv-road-signs-test', Icon: TriangleAlert, title: 'Road Signs Test', desc: 'Drill all 38 California road signs with real images and instant answers.' },
              { href: '/california-dmv-cheat-sheet', Icon: ClipboardList, title: 'DMV Cheat Sheet', desc: 'Every number and rule the test loves — BAC, curb colors, speed limits — on one page.' },
              { href: '/california-dmv-test-study-guide', Icon: BookOpen, title: 'Study Guide', desc: 'A simple 7-step plan from the handbook all the way to test day.' },
              { href: '/california-dmv-marathon-test', Icon: Timer, title: 'Marathon Test', desc: 'Every question in one run — miss one and it comes back until you master it.' },
              { href: '/20-hardest-dmv-written-test-questions', Icon: Flame, title: '20 Hardest Questions', desc: "The trickiest, most-missed questions, explained so they can't surprise you." },
              { href: '/california-dmv-fees', Icon: DollarSign, title: 'DMV Fees', desc: "License, renewal, REAL ID, and registration costs — what you'll actually pay." },
              { href: '/california-dmv-vehicle-registration', Icon: Car, title: 'Vehicle Registration', desc: 'How to register a new purchase or renew, fees, smog rules, and late penalties.' },
              { href: '/california-dmv-fee-calculator', Icon: Calculator, title: 'Fee Calculator', desc: 'Estimate your registration renewal or new-purchase fee in seconds.' },
            ].map(({ href, Icon: ToolIcon, title, desc }) => (
              <Link
                key={href}
                href={href}
                className="group bg-white rounded-xl shadow hover:shadow-lg transition-shadow border border-gray-200 hover:border-primary p-6 flex items-start gap-4"
              >
                <div className="flex-shrink-0 w-11 h-11 rounded-xl bg-primary/10 group-hover:bg-primary/20 transition-colors flex items-center justify-center">
                  <ToolIcon className="w-5 h-5 text-primary" />
                </div>
                <div>
                  <h3 className="text-lg font-bold text-gray-900 group-hover:text-primary transition-colors mb-1">
                    {title}
                  </h3>
                  <p className="text-sm text-gray-600">{desc}</p>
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

        {/* All Practice Tests */}
        <div className="mb-12">
          <div className="text-center mb-10">
            <h2 className="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
              California DMV Practice Tests
            </h2>
            <p className="text-lg text-gray-600 max-w-2xl mx-auto">
              The most comprehensive collection of California DMV practice tests. Test your knowledge with real DMV questions and get instant feedback.
            </p>
            <Link
              href="/california-dmv-practice-test"
              className="inline-block mt-5 bg-dmv-600 text-white font-bold px-6 py-3 rounded-lg shadow hover:bg-dmv-700 transition-colors"
            >
              Open the California DMV Practice Test hub →
            </Link>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 max-w-4xl mx-auto">
            {featuredTests.map((quiz) => (
              <Link
                key={quiz.id}
                href={`/practice-test/${quiz.slug}`}
                className="bg-white rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
              >
                <div className="p-6">
                  <div className="mb-3 flex items-center gap-2 flex-wrap">
                    {(quiz as { badge?: string }).badge && (
                      <span className="bg-green-600 text-white px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wide">
                        {(quiz as { badge?: string }).badge}
                      </span>
                    )}
                    <span className="bg-primary/10 text-primary px-3 py-1 rounded-full text-xs font-medium">
                      {quiz.category}
                    </span>
                  </div>
                  <h3 className="text-xl font-bold text-gray-900 mb-2 group-hover:text-primary transition-colors">
                    {quiz.title}
                  </h3>
                  <p className="text-gray-600 text-sm mb-4 line-clamp-2">
                    {quiz.description}
                  </p>
                  <div className="flex items-center justify-between text-sm text-gray-500">
                    <span>{quiz.questions.length} Questions</span>
                    <span className="text-primary font-medium group-hover:underline">
                      Start →
                    </span>
                  </div>
                </div>
              </Link>
            ))}

            {/* Flashcards Card */}
            <Link
              href="/practice-test/flashcards"
              className="bg-gradient-to-br from-purple-50 to-white border-2 border-purple-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                <div className="mb-3 flex items-center gap-2">
                  <span className="bg-purple-100 text-purple-700 px-3 py-1 rounded-full text-xs font-medium">
                    Study Tool
                  </span>
                  <Layers className="w-5 h-5 text-purple-600" />
                </div>
                <h3 className="text-xl font-bold text-gray-900 mb-2 group-hover:text-purple-600 transition-colors">
                  Interactive Flashcards
                </h3>
                <p className="text-gray-600 text-sm mb-4 line-clamp-2">
                  Master 72 essential DMV questions with interactive flashcards. Study at your own pace across 5 comprehensive sets.
                </p>
                <div className="flex items-center justify-between text-sm text-gray-500">
                  <span>72 Cards • 5 Sets</span>
                  <span className="text-purple-600 font-medium group-hover:underline">
                    Start Studying →
                  </span>
                </div>
              </div>
            </Link>

            {/* Spanish Practice Test Card */}
            <Link
              href="/muestra-del-examen-escrito-para-licencia-de-manejar"
              className="bg-gradient-to-br from-orange-50 to-white border-2 border-orange-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                <div className="mb-3 flex items-center gap-2">
                  <span className="bg-orange-100 text-orange-700 px-3 py-1 rounded-full text-xs font-medium">
                    Spanish / Español
                  </span>
                  <Globe className="w-5 h-5 text-orange-600" />
                </div>
                <h3 className="text-xl font-bold text-gray-900 mb-2 group-hover:text-orange-600 transition-colors">
                  Examen de Práctica (Español)
                </h3>
                <p className="text-gray-600 text-sm mb-4 line-clamp-2">
                  Examen de práctica del DMV en español. California DMV practice test in Spanish 2025 with complete answers.
                </p>
                <div className="flex items-center justify-between text-sm text-gray-500">
                  <span>{spanishSignTestData.quiz.questions.length} Questions</span>
                  <span className="text-orange-600 font-medium group-hover:underline">
                    Comenzar →
                  </span>
                </div>
              </div>
            </Link>

            {/* Turkish Practice Test Card */}
            <Link
              href="/dmv-turkish-test"
              className="bg-gradient-to-br from-red-50 to-white border-2 border-red-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                <div className="mb-3 flex items-center gap-2">
                  <span className="bg-red-100 text-red-700 px-3 py-1 rounded-full text-xs font-medium">
                    Turkish / Türkçe
                  </span>
                  <Globe className="w-5 h-5 text-red-600" />
                </div>
                <h3 className="text-xl font-bold text-gray-900 mb-2 group-hover:text-red-600 transition-colors">
                  DMV Türkçe Testler
                </h3>
                <p className="text-gray-600 text-sm mb-4 line-clamp-2">
                  California DMV Türkçe sürücü testleri. Turkish driving knowledge tests with complete explanations.
                </p>
                <div className="flex items-center justify-between text-sm text-gray-500">
                  <span>{turkishQuizzesData.quizzes.reduce((s, q) => s + q.questions.length, 0)} Questions • {turkishQuizzesData.quizzes.length} Tests</span>
                  <span className="text-red-600 font-medium group-hover:underline">
                    Başla →
                  </span>
                </div>
              </div>
            </Link>

            {/* Chinese Practice Test Card */}
            <Link
              href="/dmv-chinese-test"
              className="bg-gradient-to-br from-yellow-50 to-white border-2 border-yellow-200 rounded-lg shadow-lg hover:shadow-xl transition-shadow overflow-hidden group"
            >
              <div className="p-6">
                <div className="mb-3 flex items-center gap-2">
                  <span className="bg-yellow-100 text-yellow-700 px-3 py-1 rounded-full text-xs font-medium">
                    Chinese / 中文
                  </span>
                  <Globe className="w-5 h-5 text-yellow-600" />
                </div>
                <h3 className="text-xl font-bold text-gray-900 mb-2 group-hover:text-yellow-600 transition-colors">
                  DMV 中文考試
                </h3>
                <p className="text-gray-600 text-sm mb-4 line-clamp-2">
                  加州 DMV 中文駕駛考試。California DMV Chinese driving knowledge tests with complete answers.
                </p>
                <div className="flex items-center justify-between text-sm text-gray-500">
                  <span>{chineseQuizzesData.quizzes.reduce((s, q) => s + q.questions.length, 0)} Questions • {chineseQuizzesData.quizzes.length} Tests</span>
                  <span className="text-yellow-600 font-medium group-hover:underline">
                    開始 →
                  </span>
                </div>
              </div>
            </Link>
          </div>

          <div className="text-center mt-8">
            <Link
              href="/practice-test"
              className="inline-block text-primary hover:text-primary-600 font-semibold text-lg"
            >
              View All Practice Tests →
            </Link>
          </div>
        </div>

        {/* Specialized Driver Guides */}
        <div className="mb-12">
          <div className="text-center mb-10">
            <h2 className="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
              Specialized Driver Guides
            </h2>
            <p className="text-lg text-gray-600 max-w-2xl mx-auto">
              Complete 2026 guides for teens, seniors, veterans, commercial drivers, and other groups with unique California DMV requirements.
            </p>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 max-w-5xl mx-auto">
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
                className="group flex items-start gap-4 bg-white border-2 border-gray-100 hover:border-primary/40 rounded-xl p-5 shadow-sm hover:shadow-lg transition-all"
              >
                <div className="flex-shrink-0 w-9 h-9 rounded-lg bg-gray-100 group-hover:bg-primary/10 transition-colors flex items-center justify-center">
                  <GuideIcon className="w-4 h-4 text-gray-500 group-hover:text-primary transition-colors" />
                </div>
                <div className="flex-1 min-w-0">
                  <h3 className="font-bold text-gray-900 group-hover:text-primary transition-colors mb-1">
                    {title}
                  </h3>
                  <p className="text-sm text-gray-600 line-clamp-2">{desc}</p>
                </div>
                <ChevronRight className="w-4 h-4 text-primary flex-shrink-0 group-hover:translate-x-1 transition-transform mt-0.5" />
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
