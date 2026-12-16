import Header from '@/components/Header';
import Footer from '@/components/Footer';
import CookieBanner from '@/components/CookieBanner';
import { Lightbulb, ArrowLeft } from 'lucide-react';
import QuizEngine from '@/components/quiz/QuizEngine';
import QuizAllQuestions from '@/components/quiz/QuizAllQuestions';
import Leaderboard from '@/components/quiz/Leaderboard';
import QuizViewTracker from '@/components/quiz/QuizViewTracker';
import RelatedQuizzes from '@/components/quiz/RelatedQuizzes';
import { getBaseViews } from '@/lib/quiz-base-views';
import AppPromotion from '@/components/AppPromotion';
import { notFound } from 'next/navigation';
import Link from 'next/link';
import { getAllFixedQuizzes } from '@/lib/allQuizzes';
import { fetchLeaderboard } from '@/lib/leaderboard';

const allQuizzes = getAllFixedQuizzes();

// Regenerate the static page periodically so the server-rendered leaderboard
// snapshot (used for first paint + crawlers) doesn't stay frozen at build time.
// The Leaderboard widget also refreshes live on the client.
export const revalidate = 300;

export async function generateStaticParams() {
  return allQuizzes.map((quiz) => ({
    slug: quiz.slug,
  }));
}

const SITE_URL = 'https://dmvcalifornia.us';

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const quiz = allQuizzes.find((q) => q.slug === slug);

  if (!quiz) {
    return {
      title: 'Quiz Not Found',
    };
  }

  const url = `${SITE_URL}/practice-test/${quiz.slug}`;
  const lang = quiz.language || 'en';
  const seoTitle = quiz.metaTitle || quiz.title;

  return {
    title: seoTitle,
    description: quiz.description,
    alternates: {
      canonical: url,
    },
    openGraph: {
      title: seoTitle,
      description: quiz.description,
      url,
      type: 'website',
      siteName: 'DMV California',
      locale: lang === 'en' ? 'en_US' : lang,
    },
    twitter: {
      card: 'summary_large_image',
      title: seoTitle,
      description: quiz.description,
    },
  };
}

export default async function QuizPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const quiz = allQuizzes.find((q) => q.slug === slug);

  if (!quiz) {
    notFound();
  }

  // Use the quiz's id field for leaderboard tracking
  const quizId = quiz.id;

  // Related tests for cross-linking (same category first, then same language,
  // then anything) — lifts pageviews-per-session.
  const lang = (quiz.language as string) || 'en';
  const others = allQuizzes.filter((q) => q.slug !== quiz.slug);
  const sameCategory = others.filter((q) => q.category === quiz.category);
  const sameLanguage = others.filter(
    (q) => ((q.language as string) || 'en') === lang && q.category !== quiz.category
  );
  const picked = [...sameCategory, ...sameLanguage];
  const rest = others.filter((q) => !picked.includes(q));
  const relatedQuizzes = [...picked, ...rest].slice(0, 6).map((q) => ({
    slug: q.slug,
    title: q.title,
    category: q.category,
    questionCount: q.questions.length,
    language: (q.language as string) || 'en',
  }));

  // Fetch leaderboard from MongoDB API
  const quizLeaderboard = await fetchLeaderboard(quizId);

  const quizSchema = {
    '@context': 'https://schema.org',
    '@type': 'Quiz',
    name: quiz.title,
    description: quiz.description,
    url: `${SITE_URL}/practice-test/${quiz.slug}`,
    educationalLevel: 'Beginner',
    inLanguage: quiz.language || 'en',
    about: {
      '@type': 'Thing',
      name: 'California DMV written knowledge test',
    },
    hasPart: quiz.questions.slice(0, 10).map((q) => ({
      '@type': 'Question',
      eduQuestionType: 'Multiple choice',
      name: q.question,
      text: q.question,
      encodingFormat: 'text/plain',
      learningResourceType: 'Practice problem',
      assesses: q.category,
      comment: { '@type': 'Comment', text: `Category: ${q.category}` },
      educationalAlignment: {
        '@type': 'AlignmentObject',
        alignmentType: 'educationalSubject',
        targetName: q.category,
      },
      typicalAgeRange: '16-99',
      suggestedAnswer: q.options.map((option, index) => ({
        '@type': 'Answer',
        text: option,
        position: index,
        encodingFormat: 'text/plain',
      })),
      acceptedAnswer: {
        '@type': 'Answer',
        text: q.options[q.correctAnswer],
        position: q.correctAnswer,
        encodingFormat: 'text/plain',
        ...(q.explanation
          ? {
              comment: { '@type': 'Comment', text: q.explanation },
              answerExplanation: { '@type': 'Comment', text: q.explanation },
            }
          : {}),
      },
    })),
    provider: {
      '@type': 'Organization',
      name: 'DMV California',
      url: SITE_URL,
    },
  };

  return (
    <>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(quizSchema) }}
      />
      <Header />

      <main className="min-h-screen bg-gray-50 py-5 md:py-6" data-app-lang={quiz.language || 'en'}>
        <div className="container mx-auto px-4">
          {/* Compact header: the first question should be on screen without
              scrolling, so the long description sits below the quiz. */}
          <div className="max-w-6xl mx-auto mb-4 md:mb-5">
            <Link
              href="/practice-test"
              className="text-dmv-700 hover:text-dmv-950 font-semibold text-sm inline-flex items-center gap-1.5"
            >
              <ArrowLeft className="w-4 h-4" /> All practice tests
            </Link>
            <div className="mt-2 flex flex-col lg:flex-row lg:items-center lg:justify-between gap-3">
              <div className="flex flex-wrap items-center gap-x-3 gap-y-2 min-w-0">
                <h1 className="text-2xl md:text-3xl font-extrabold tracking-tight text-gray-900">
                  {quiz.title}
                </h1>
                <span className="bg-primary-100 text-primary-800 px-2.5 py-1 rounded-full text-xs font-bold">
                  {quiz.category}
                </span>
              </div>
              <ul className="flex flex-wrap items-center gap-2 text-sm font-semibold text-gray-800">
                <li className="bg-white border border-gray-300 rounded-full px-3.5 py-1.5">{quiz.questions.length} questions</li>
                <li className="bg-white border border-gray-300 rounded-full px-3.5 py-1.5">{quiz.passingScore}% to pass</li>
                {quiz.timeLimit && (
                  <li className="bg-white border border-gray-300 rounded-full px-3.5 py-1.5">{quiz.timeLimit} minutes</li>
                )}
              </ul>
            </div>
          </div>

          {/* Centered Layout with Space for Ads */}
          <div className="max-w-6xl mx-auto">
            <div className="grid grid-cols-1 lg:grid-cols-[1fr_360px] gap-6">
              {/* Quiz Engine */}
              <div>
                <QuizEngine
                  quiz={quiz}
                  quizId={quizId}
                  nextQuiz={
                    relatedQuizzes[0]
                      ? { slug: relatedQuizzes[0].slug, title: relatedQuizzes[0].title }
                      : undefined
                  }
                />
                <section className="mt-6 bg-white rounded-2xl border border-gray-200 p-6">
                  <h2 className="text-lg font-bold text-gray-900">About this test</h2>
                  <p className="mt-2 text-gray-600 leading-relaxed">{quiz.description}</p>
                  <div className="mt-4">
                    <QuizViewTracker quizId={quizId} baseViews={getBaseViews(quizId)} variant="prominent" />
                  </div>
                </section>
                <QuizAllQuestions questions={quiz.questions} />
              </div>

              {/* Compact Sidebar */}
              <div className="lg:col-span-1">
                <div className="sticky top-36 space-y-4">
                  <Leaderboard
                    entries={quizLeaderboard}
                    quizTitle={quiz.title}
                    quizId={quizId}
                    limit={10}
                  />

                  {/* App Promotion */}
                  <AppPromotion variant="compact" />

                  {/* Compact Quick Tips Card */}
                  <div className="bg-white border border-gray-200 rounded-2xl p-4">
                  <h3 className="text-base font-bold text-gray-900 mb-2 flex items-center gap-1">
                    <Lightbulb className="w-4 h-4 text-amber-500 flex-shrink-0" /> Quick Tips
                  </h3>
                  <ul className="space-y-1.5 text-sm text-gray-700">
                    <li className="flex items-start gap-2">
                      <svg className="w-4 h-4 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                      </svg>
                      <span>Read each question carefully</span>
                    </li>
                    <li className="flex items-start gap-2">
                      <svg className="w-4 h-4 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                      </svg>
                      <span>Check the explanation for each answer</span>
                    </li>
                    <li className="flex items-start gap-2">
                      <svg className="w-4 h-4 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                      </svg>
                      <span>Your progress is automatically saved</span>
                    </li>
                    <li className="flex items-start gap-2">
                      <svg className="w-4 h-4 text-blue-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                      </svg>
                      <span>Retake as many times as you need</span>
                    </li>
                  </ul>
                </div>
                </div>
              </div>
            </div>
          </div>
        </div>
        <RelatedQuizzes quizzes={relatedQuizzes} simulatorLang={lang} />
      </main>

      <Footer />
      <CookieBanner />
    </>
  );
}
