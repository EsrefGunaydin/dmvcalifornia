import Link from 'next/link';
import type { ReactNode } from 'react';
import QuizViewTracker from '@/components/quiz/QuizViewTracker';
import { getBaseViews } from '@/lib/quiz-base-views';
import { getAllFixedQuizzes } from '@/lib/allQuizzes';
import { ArrowRight, ChevronDown } from 'lucide-react';
import { NavyHero, SectionHeading, CtaBand, btnPrimary, btnOnNavy } from '@/components/landing/ui';
import SampleQuestion from '@/components/landing/SampleQuestion';

// Facts about curb colors get a swatch of the color itself.
const CURB_COLORS: Record<string, string> = {
  'white curb': 'bg-white',
  'green curb': 'bg-green-700',
  'yellow curb': 'bg-yellow-400',
  'red curb': 'bg-red-600',
  'blue curb': 'bg-blue-700',
};

const KEEP_STUDYING = [
  { href: '/california-dmv-cheat-sheet', label: 'DMV Cheat Sheet' },
  { href: '/california-dmv-road-signs-test', label: 'Road Signs Test' },
  { href: '/practice-test/california-dmv-practice-test-2026', label: 'Full 2026 Test' },
  { href: '/practice-test', label: 'All Practice Tests' },
];

export interface TopicFact {
  term: string;
  detail: string;
}
export interface TopicFaq {
  q: string;
  a: string;
}

export interface TopicTestLandingProps {
  icon: ReactNode;
  h1: string;
  /** Lead paragraph (HTML-free). */
  intro: string;
  /** Existing quiz slug to funnel into, e.g. practice-test-dui-laws-and-safety-requirements */
  quizSlug: string;
  /** Question categories that count as on-topic for the hero sample question. */
  sampleCategories?: string[];
  quizLabel: string;
  factsTitle: string;
  facts: TopicFact[];
  faq: TopicFaq[];
  /** No longer used: every topic page shares the navy hero. Kept so callers still type-check. */
  gradient?: string;
}

/**
 * Reusable SEO landing page for a single DMV topic. Holds unique study content
 * (facts + FAQ) and funnels to the matching practice quiz — no quiz duplication,
 * so no duplicate-content risk.
 */
export default function TopicTestLanding({
  icon,
  h1,
  intro,
  quizSlug,
  sampleCategories,
  quizLabel,
  factsTitle,
  facts,
  faq,
}: TopicTestLandingProps) {
  const faqSchema = {
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    mainEntity: faq.map((f) => ({
      '@type': 'Question',
      name: f.q,
      acceptedAnswer: { '@type': 'Answer', text: f.a },
    })),
  };

  // One real question for the hero. The linked quizzes mix topics, so pick a
  // question tagged with this page's topic: from the linked quiz first, then
  // from any quiz in the same language. Short text-only stems fit the card.
  const allQuizzes = getAllFixedQuizzes();
  const quiz = allQuizzes.find((q) => q.slug === quizSlug);
  const fitsCard = (q: { image?: string; options: string[]; question: string }) =>
    !q.image && q.options.length <= 4 && q.question.length <= 140;
  const onTopic = (q: { category?: string }) =>
    !!sampleCategories?.length && !!q.category && sampleCategories.includes(q.category);
  const sample =
    quiz?.questions.find((q) => fitsCard(q) && onTopic(q)) ??
    allQuizzes
      .filter((q) => q.language === quiz?.language)
      .flatMap((q) => q.questions)
      .find((q) => fitsCard(q) && onTopic(q)) ??
    quiz?.questions.find(fitsCard) ??
    quiz?.questions.find((q) => !q.image);
  const quizHref = `/practice-test/${quizSlug}`;

  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(faqSchema) }} />

      <main className="min-h-screen bg-gray-50">
        <NavyHero
          crumbs={[{ label: 'Practice tests', href: '/practice-test' }, { label: h1 }]}
          eyebrow={
            <div className="w-14 h-14 rounded-2xl bg-white/10 flex items-center justify-center [&>svg]:w-7 [&>svg]:h-7" aria-hidden="true">
              {icon}
            </div>
          }
          title={h1}
          lead={intro}
          actions={
            <>
              <Link href={quizHref} className={btnPrimary}>
                {quizLabel} <ArrowRight className="w-5 h-5 flex-shrink-0" />
              </Link>
              <a href="#key-facts" className={btnOnNavy}>See the rules</a>
            </>
          }
          note="Free. No signup. Instant feedback on every answer."
          aside={
            sample ? (
              <SampleQuestion
                question={sample.question}
                options={sample.options}
                correctAnswer={sample.correctAnswer}
                explanation={sample.explanation}
                href={quizHref}
                source={quizSlug}
              />
            ) : undefined
          }
        >
          <QuizViewTracker
            quizId={`topic-landing-${quizSlug}`}
            baseViews={getBaseViews(`topic-landing-${quizSlug}`)}
            variant="prominent"
          />
        </NavyHero>

        <div className="container mx-auto px-4 py-10 md:py-12">
          <div className="max-w-5xl mx-auto flex flex-col gap-10 md:gap-12">
            {/* Key facts */}
            <section id="key-facts" className="scroll-mt-36">
              <SectionHeading title={factsTitle} className="mb-4" />
              <dl className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5">
                {facts.map((f) => {
                  const swatch = CURB_COLORS[f.term.toLowerCase()];
                  return (
                    <div key={f.term} className="bg-white rounded-2xl border border-gray-200 overflow-hidden">
                      {swatch && <div className={`h-9 border-b border-gray-300 ${swatch}`} aria-hidden="true" />}
                      <div className="p-4">
                        <dt className="font-bold text-gray-900">{f.term}</dt>
                        <dd className="text-[15px] text-gray-600 mt-1 leading-snug">{f.detail}</dd>
                      </div>
                    </div>
                  );
                })}
              </dl>
            </section>

            <CtaBand
              title="Ready to practice?"
              text="Test yourself on these exact rules with instant feedback."
              href={quizHref}
              label={quizLabel}
            />

            {/* FAQ */}
            <section>
              <SectionHeading title="Frequently asked questions" className="mb-4" />
              <div className="space-y-3">
                {faq.map((f, i) => (
                  <details key={i} open={i === 0} className="group bg-white rounded-2xl border border-gray-200 p-4 md:p-5">
                    <summary className="font-bold text-gray-900 cursor-pointer list-none flex justify-between items-center gap-3">
                      {f.q}
                      <ChevronDown className="w-5 h-5 text-dmv-700 flex-shrink-0 group-open:rotate-180 transition-transform" aria-hidden="true" />
                    </summary>
                    <p className="text-gray-700 mt-3 leading-relaxed">{f.a}</p>
                  </details>
                ))}
              </div>
            </section>

            {/* Internal links */}
            <section>
              <h2 className="text-xl font-extrabold text-gray-900 mb-4">Keep studying</h2>
              <div className="flex flex-wrap gap-2.5">
                {KEEP_STUDYING.map((l) => (
                  <Link
                    key={l.href}
                    href={l.href}
                    className="inline-flex items-center min-h-[44px] px-4 rounded-full bg-white border border-gray-300 text-gray-900 font-semibold text-[15px] hover:border-dmv-600 hover:text-dmv-700 transition-colors"
                  >
                    {l.label}
                  </Link>
                ))}
              </div>
            </section>
          </div>
        </div>
      </main>
    </>
  );
}
