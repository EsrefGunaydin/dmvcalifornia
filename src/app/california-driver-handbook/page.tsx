import { Metadata } from 'next';
import Link from 'next/link';
import Header from '@/components/Header';
import Footer from '@/components/Footer';
import CookieBanner from '@/components/CookieBanner';
import MultiplexAd from '@/components/MultiplexAd';
import { HANDBOOK_EDITIONS } from '@/data/handbook-editions';
import { ArrowRight } from 'lucide-react';
import { NavyHero, HeroCard, SectionHeading, CtaBand, btnPrimary, btnOnNavy, tag } from '@/components/landing/ui';

const pill =
  'inline-flex items-center min-h-[44px] px-4 rounded-full bg-white border border-gray-300 text-gray-900 font-semibold text-[15px] hover:border-dmv-600 hover:text-dmv-700 transition-colors';

const STEPS = [
  { title: 'Read the handbook', text: 'The official study source for the written test.', href: '#languages' },
  { title: 'Skim the cheat sheet', text: 'Key numbers and rules on one page.', href: '/california-dmv-cheat-sheet' },
  { title: 'Take a full practice test', text: 'Same format as the real written exam.', href: '/practice-test/california-dmv-practice-test-2026' },
];

const SITE_URL = 'https://dmvcalifornia.us';

export const metadata: Metadata = {
  title: 'California Driver Handbook 2026 — Free PDF in Multiple Languages',
  description:
    'California Driver Handbook, free: read a summary and download the current official PDF in English, Spanish, Chinese, Vietnamese, Russian and more.',
  alternates: { canonical: `${SITE_URL}/california-driver-handbook` },
  openGraph: { title: 'California Driver Handbook 2026 — Free PDF & Study Guide', type: 'website' },
};

const FAQ = [
  {
    q: 'Where can I download the California Driver Handbook?',
    a: 'You can download the official California Driver Handbook PDF for free below in several languages. English, Spanish, Chinese, Vietnamese, Russian, Armenian, Hindi and Punjabi are the current edition from the California DMV. Korean, Arabic and Farsi are older copies, because the DMV no longer publishes those.',
  },
  {
    q: 'Is the California Driver Handbook free?',
    a: 'Yes. The California DMV publishes the handbook free of charge. This page lets you read a summary and download the official PDF at no cost, and practice with free DMV tests.',
  },
  {
    q: 'What is the latest edition of the California Driver Handbook?',
    a: 'The current edition is the 2025 California Driver Handbook (form DL 600, revised June 2025). It is the official study source for the DMV written knowledge test.',
  },
  {
    q: 'Is there a 2026 California Driver Handbook?',
    a: 'Not yet. As of December 2026, the DMV website still lists the June 2025 revision as its current handbook, so that is the one to study.',
  },
];

export default function CaliforniaDriverHandbookHub() {
  const english = HANDBOOK_EDITIONS.find((e) => e.editionSlug === 'california-driver-handbook-english') ?? HANDBOOK_EDITIONS[0];
  const faqSchema = {
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    mainEntity: FAQ.map((f) => ({ '@type': 'Question', name: f.q, acceptedAnswer: { '@type': 'Answer', text: f.a } })),
  };
  const breadcrumbSchema = {
    '@context': 'https://schema.org',
    '@type': 'BreadcrumbList',
    itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'Home', item: `${SITE_URL}/` },
      { '@type': 'ListItem', position: 2, name: 'California Driver Handbook', item: `${SITE_URL}/california-driver-handbook` },
    ],
  };

  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(faqSchema) }} />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(breadcrumbSchema) }} />
      <Header />

      <main className="min-h-screen bg-gray-50">
        <NavyHero
          crumbs={[{ label: 'Home', href: '/' }, { label: 'California Driver Handbook' }]}
          title="California Driver Handbook 2026"
          lead="The official DMV study guide for the California written test, free to read and download. Choose your language, then practice with our free tests."
          actions={
            <>
              <Link href={`/california-driver-handbook/${english.editionSlug}`} className={btnPrimary}>
                Read the English handbook <ArrowRight className="w-5 h-5 flex-shrink-0" />
              </Link>
              <a href="#languages" className={btnOnNavy}>Choose a language</a>
            </>
          }
          aside={
            <HeroCard>
              <h2 className="text-lg font-bold mb-4">Read it, then practice</h2>
              <ol className="space-y-4">
                {STEPS.map((step, i) => (
                  <li key={step.title}>
                    <Link href={step.href} className="flex items-start gap-3.5 group">
                      <span className="flex-shrink-0 w-9 h-9 rounded-full bg-dmv-950 text-white font-extrabold flex items-center justify-center">{i + 1}</span>
                      <span>
                        <span className="block font-bold text-gray-900 group-hover:text-dmv-700">{step.title}</span>
                        <span className="block text-[15px] text-gray-600">{step.text}</span>
                      </span>
                    </Link>
                  </li>
                ))}
              </ol>
            </HeroCard>
          }
        />

        <div className="container mx-auto px-4 py-10 max-w-6xl">
          {/* Language cards */}
          <section id="languages" className="scroll-mt-36 mb-8">
            <SectionHeading
              title="Read and download by language"
              sub="Each language has the handbook and a free practice test in the same language."
              className="mb-5"
            />
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
              {HANDBOOK_EDITIONS.map((e) => (
                <div key={e.editionSlug} className="bg-white rounded-2xl border border-gray-200 p-5 flex flex-col gap-2">
                  <h3 className="text-lg font-bold text-gray-900">
                    <bdi>{e.nativeName}</bdi>
                    {e.nativeName !== e.englishName && (
                      <span className="text-gray-600 font-medium text-[15px]"> ({e.englishName})</span>
                    )}
                  </h3>
                  <span className={`${tag} self-start ${e.pdfCurrent ? 'bg-green-100 text-green-900' : 'bg-dmv-100 text-dmv-950'}`}>
                    {e.pdfCurrent ? 'Current edition (June 2025)' : 'Older copy'}
                  </span>
                  <div className="mt-auto pt-2 flex flex-wrap gap-x-4 font-bold text-[15px]">
                    <Link href={`/california-driver-handbook/${e.editionSlug}`} className="inline-flex items-center min-h-[44px] text-dmv-700 hover:text-dmv-950">
                      Handbook →
                    </Link>
                    <Link href={e.testHref} className="inline-flex items-center min-h-[44px] text-primary-700 hover:text-primary-800">
                      Practice test →
                    </Link>
                  </div>
                </div>
              ))}
            </div>
          </section>

          <MultiplexAd />

          <CtaBand
            className="my-8"
            title="Finished reading?"
            text="Take practice tests until the rules are automatic. Free, no signup."
            href="/california-dmv-practice-test"
            label="Free practice test"
          />
          <div className="flex flex-wrap gap-2.5 mb-8">
            <Link href="/california-dmv-road-signs-test" className={pill}>Road signs test</Link>
            <Link href="/california-dmv-test-study-guide" className={pill}>Study guide</Link>
            <Link href="/california-dmv-cheat-sheet" className={pill}>DMV cheat sheet</Link>
          </div>

          {/* FAQ */}
          <section className="my-8">
            <h2 className="text-2xl font-extrabold text-gray-900 mb-5">Frequently asked questions</h2>
            <div className="space-y-3">
              {FAQ.map((f) => (
                <details key={f.q} className="group bg-white rounded-2xl border border-gray-200 p-4 md:p-5">
                  <summary className="font-semibold text-gray-900 cursor-pointer list-none flex justify-between items-center">
                    {f.q}
                    <span className="text-dmv-700 group-open:rotate-180 transition-transform ml-2">▾</span>
                  </summary>
                  <p className="text-gray-700 mt-3 leading-relaxed">{f.a}</p>
                </details>
              ))}
            </div>
          </section>

          <p className="text-xs text-gray-600 mt-8">
            Source: California Department of Motor Vehicles (DMV). Provided here as a free study aid.{' '}
            <a href="https://www.dmv.ca.gov/portal/handbook/california-driver-handbook/" target="_blank" rel="noopener noreferrer" className="underline">
              Official handbook ↗
            </a>
          </p>
        </div>
      </main>

      <Footer />
      <CookieBanner />
    </>
  );
}
