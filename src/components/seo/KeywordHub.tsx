import Link from 'next/link';
import Header from '@/components/Header';
import Footer from '@/components/Footer';
import CookieBanner from '@/components/CookieBanner';
import type { KeywordHub as Hub, HubCard, HubSection, HubRoadmap } from '@/data/seo-hubs';
import { videoMetadata, secondsToIso8601Duration } from '@/data/video-metadata';
import HeroStampBadge from '@/components/seo/HeroStampBadge';
import {
  GraduationCap, FileCheck, Users, ClipboardCheck, BadgeCheck, ShieldAlert,
  Cake, BookOpen, Car, Calendar, Building2, ArrowRight, type LucideIcon,
} from 'lucide-react';
import { hubLabels, type HubLabels } from '@/lib/hub-labels';
import { Crumbs, btnPrimary, btnOnNavy } from '@/components/landing/ui';

const SITE_URL = 'https://dmvcalifornia.us';

const ROADMAP_ICONS: Record<string, LucideIcon> = {
  GraduationCap, FileCheck, Users, ClipboardCheck, BadgeCheck, ShieldAlert,
  Cake, BookOpen, Car, Calendar, Building2,
};

function ClockIcon() {
  return (
    <svg className="w-4 h-4 text-dmv-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
    </svg>
  );
}

function FreePill({ t }: { t: HubLabels }) {
  return (
    <span className="inline-flex items-center gap-1 bg-green-100 text-green-700 text-xs font-bold px-2.5 py-1 rounded-full">
      ★ {t.free}
    </span>
  );
}

function FullCard({ card, t }: { card: HubCard; t: HubLabels }) {
  return (
    <Link
      href={card.href}
      className="group bg-white rounded-xl border-2 border-gray-100 hover:border-dmv-400 hover:shadow-lg transition-all p-5 flex flex-col"
    >
      <div className="flex items-start justify-between gap-2 mb-2">
        <h3 className="text-lg font-bold text-gray-900 group-hover:text-dmv-700 transition-colors">
          {card.label}
        </h3>
        <div className="flex flex-col items-end gap-1 flex-shrink-0">
          <FreePill t={t} />
          {card.badge && (
            <span className="bg-dmv-100 text-dmv-800 text-[10px] font-bold px-2 py-0.5 rounded-full uppercase tracking-wide">
              {card.badge}
            </span>
          )}
        </div>
      </div>
      {card.description && <p className="text-sm text-gray-600 mb-3">{card.description}</p>}
      <div className="mt-auto flex items-center justify-between pt-3 border-t border-gray-100">
        {typeof card.questions === 'number' ? (
          <span className="flex items-center gap-1.5 text-sm text-gray-500">
            <ClockIcon /> <bdi>{t.questions(card.questions)}</bdi>
          </span>
        ) : (
          <span className="text-sm text-gray-400">{t.freeTool}</span>
        )}
        <span className="text-dmv-600 font-semibold text-sm group-hover:translate-x-0.5 transition-transform">
          <bdi>{t.open}</bdi> →
        </span>
      </div>
    </Link>
  );
}

function FeaturedCard({ card, t }: { card: HubCard; t: HubLabels }) {
  return (
    <Link
      href={card.href}
      className="group bg-dmv-50 rounded-2xl border-2 border-dmv-300 hover:border-dmv-500 hover:shadow-xl transition-all p-7 flex flex-col"
    >
      <div className="flex items-start justify-between gap-2 mb-3">
        <h3 className="text-2xl font-extrabold text-dmv-900 group-hover:text-dmv-700 transition-colors">
          {card.label}
        </h3>
        <div className="flex flex-col items-end gap-1 flex-shrink-0">
          <FreePill t={t} />
          {card.badge && (
            <span className="bg-dmv-600 text-white text-[10px] font-bold px-2 py-0.5 rounded-full uppercase tracking-wide">
              {card.badge}
            </span>
          )}
        </div>
      </div>
      {card.description && <p className="text-base text-gray-700 mb-4">{card.description}</p>}
      <div className="mt-auto flex items-center justify-between pt-4 border-t border-dmv-200">
        {typeof card.questions === 'number' ? (
          <span className="flex items-center gap-1.5 text-base font-medium text-gray-600">
            <ClockIcon /> <bdi>{t.questions(card.questions)}</bdi>
          </span>
        ) : (
          <span className="text-base text-gray-400">{t.freeTool}</span>
        )}
        <span className="text-dmv-700 font-bold text-base group-hover:translate-x-0.5 transition-transform">
          <bdi>{t.open}</bdi> →
        </span>
      </div>
    </Link>
  );
}

function CompactCard({ card }: { card: HubCard }) {
  return (
    <Link
      href={card.href}
      className="group bg-white rounded-lg border border-gray-200 hover:border-dmv-400 hover:shadow-md transition-all p-3.5 flex items-center justify-between gap-2"
    >
      <span className="text-sm font-semibold text-gray-800 group-hover:text-dmv-700 transition-colors">
        {card.label}
      </span>
      {typeof card.questions === 'number' && (
        <span className="text-xs text-gray-400 flex-shrink-0">{card.questions} Q</span>
      )}
    </Link>
  );
}

function Roadmap({ roadmap }: { roadmap: HubRoadmap }) {
  return (
    <section className="mb-10">
      <h2 className="text-2xl font-bold text-gray-900 mb-1">{roadmap.title}</h2>
      {roadmap.subtitle && <p className="text-gray-600 mb-2">{roadmap.subtitle}</p>}
      {roadmap.sourceLink && (
        <a
          href={roadmap.sourceLink.href}
          target="_blank"
          rel="noopener noreferrer"
          className="inline-block text-sm font-medium text-dmv-600 hover:text-dmv-800 hover:underline mb-5"
        >
          {roadmap.sourceLink.label} ↗
        </a>
      )}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        {roadmap.steps.map((step, i) => {
          const StepIcon = ROADMAP_ICONS[step.icon];
          return (
            <div key={step.title} className="relative bg-gray-50 rounded-xl border border-gray-200 p-5 pt-6">
              <div className="flex items-start justify-between mb-3">
                <span className="flex-shrink-0 w-9 h-9 rounded-full bg-dmv-600 text-white font-bold flex items-center justify-center text-sm">
                  {i + 1}
                </span>
                {StepIcon && (
                  <span className="flex-shrink-0 w-12 h-12 rounded-full bg-dmv-50 flex items-center justify-center">
                    <StepIcon className="w-7 h-7 text-dmv-600" />
                  </span>
                )}
              </div>
              <h3 className="font-bold text-gray-900 mb-1.5">{step.title}</h3>
              <p className="text-sm text-gray-600 leading-relaxed">{step.description}</p>
              {step.link && (
                <Link href={step.link.href} className="inline-block mt-3 text-sm font-semibold text-dmv-600 hover:text-dmv-800">
                  {step.link.label} →
                </Link>
              )}
            </div>
          );
        })}
      </div>
    </section>
  );
}

function Section({ section, t }: { section: HubSection; t: HubLabels }) {
  return (
    <section className="mb-10">
      <h2 className="text-2xl font-bold text-gray-900 mb-1">{section.title}</h2>
      {section.subtitle && <p className="text-gray-600 mb-5">{section.subtitle}</p>}
      {section.variant === 'compact' ? (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
          {section.cards.map((c) => (
            <CompactCard key={c.href} card={c} />
          ))}
        </div>
      ) : section.variant === 'featured' ? (
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
          {section.cards.map((c) => (
            <FeaturedCard key={c.href} card={c} t={t} />
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {section.cards.map((c) => (
            <FullCard key={c.href} card={c} t={t} />
          ))}
        </div>
      )}
    </section>
  );
}

export default function KeywordHub({ config }: { config: Hub }) {
  const url = `${SITE_URL}/${config.slug}`;
  const t = hubLabels(config.slug);
  const fullTests = config.sections.find((s) => s.variant === 'cards' || s.variant === 'featured')?.cards ?? [];

  const breadcrumbSchema = {
    '@context': 'https://schema.org',
    '@type': 'BreadcrumbList',
    itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'Home', item: `${SITE_URL}/` },
      { '@type': 'ListItem', position: 2, name: config.breadcrumbLabel, item: url },
    ],
  };
  const itemListSchema = {
    '@context': 'https://schema.org',
    '@type': 'ItemList',
    name: config.metaTitle,
    numberOfItems: fullTests.length,
    itemListElement: fullTests.map((c, i) => ({
      '@type': 'ListItem',
      position: i + 1,
      item: {
        '@type': 'LearningResource',
        name: c.label,
        url: `${SITE_URL}${c.href}`,
        learningResourceType: 'Practice Test',
        educationalLevel: 'Learner’s Permit',
        isAccessibleForFree: true,
      },
    })),
  };
  const appSchema = {
    '@context': 'https://schema.org',
    '@type': 'WebApplication',
    name: config.metaTitle,
    url,
    applicationCategory: 'EducationalApplication',
    operatingSystem: 'All',
    offers: { '@type': 'Offer', price: '0.00', priceCurrency: 'USD', url },
  };
  const faqSchema = {
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    mainEntity: config.faq.map((f) => ({
      '@type': 'Question',
      name: f.q,
      acceptedAnswer: { '@type': 'Answer', text: f.a },
    })),
  };

  const video = config.youtubeId ? videoMetadata[config.youtubeId] : undefined;
  const videoSchema = config.youtubeId && video
    ? {
        '@context': 'https://schema.org',
        '@type': 'VideoObject',
        name: video.title,
        description: video.description,
        thumbnailUrl: [
          `https://i.ytimg.com/vi/${config.youtubeId}/maxresdefault.jpg`,
          `https://i.ytimg.com/vi/${config.youtubeId}/hqdefault.jpg`,
        ],
        uploadDate: video.uploadDate,
        duration: secondsToIso8601Duration(video.durationSeconds),
        embedUrl: `https://www.youtube.com/embed/${config.youtubeId}`,
      }
    : null;

  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(breadcrumbSchema) }} />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(itemListSchema) }} />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(appSchema) }} />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(faqSchema) }} />
      {videoSchema && (
        <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(videoSchema) }} />
      )}
      <Header />

      <main className="min-h-screen bg-gray-50">
        {/* Navy hero, shared with the other landing pages */}
        <section className="bg-dmv-950 text-white">
          <div className="relative container mx-auto px-4 py-10 md:py-12">
            <Crumbs items={[{ label: t.home ?? 'Home', href: '/' }, { label: config.breadcrumbLabel }]} />

            {/* Switcher between sibling hubs (languages, states, vehicles) */}
            <nav aria-label="Related practice tests" className="flex flex-wrap gap-2 mt-5 mb-6">
              {config.vehicleTabs.map((t) => (
                <Link
                  key={t.label}
                  href={t.href}
                  aria-current={t.active ? 'page' : undefined}
                  className={`inline-flex items-center min-h-[44px] px-4 rounded-full text-sm font-semibold border transition-colors ${
                    t.active
                      ? 'bg-white border-white text-dmv-950'
                      : 'border-dmv-400 text-white hover:border-white'
                  }`}
                >
                  {t.label}
                </Link>
              ))}
            </nav>

            {config.heroBadge && (
              <div className="absolute top-1/2 right-0 -translate-y-1/2">
                <HeroStampBadge text={config.heroBadge} />
              </div>
            )}

            <div className="max-w-3xl">
              <h1 className="text-3xl md:text-4xl lg:text-5xl font-extrabold tracking-tight leading-[1.1] mb-4">{config.h1}</h1>
              <p className="text-lg md:text-xl text-dmv-100 leading-relaxed mb-6">{config.heroSubtitle}</p>
              <div className="flex flex-wrap gap-3">
                <Link href={fullTests[0]?.href ?? '#tests'} lang={t.lang} dir={t.rtl ? 'rtl' : undefined} className={btnPrimary}>
                  {t.start} <ArrowRight className={`w-5 h-5 flex-shrink-0 ${t.rtl ? 'rotate-180' : ''}`} />
                </Link>
                <a href="#tests" lang={t.lang} className={btnOnNavy}>{t.seeAll}</a>
              </div>
              <p className="text-sm text-dmv-200 font-medium mt-5">{config.trustLine}</p>
            </div>
          </div>
        </section>

        {/* Two-column layout */}
        <div className="container mx-auto px-4 py-10">
          <div className="grid grid-cols-1 lg:grid-cols-[300px_1fr] gap-8">
            {/* Sidebar */}
            <aside className="space-y-6">
              <div className="bg-white rounded-2xl border border-gray-200 p-5">
                <h2 className="text-lg font-bold text-gray-900 mb-4">{config.sidebarTitle || t.requirements || 'California license requirements'}</h2>
                {config.sidebarRequirements.map((block) => (
                  <div key={block.title} className="mb-4 last:mb-0">
                    <h3 className="font-semibold text-gray-900 mb-2">{block.title}</h3>
                    <ul className="space-y-1.5">
                      {block.items.map((it) => (
                        <li key={it} className="text-sm text-gray-600 flex gap-2">
                          <span className="text-dmv-400 flex-shrink-0">•</span>
                          <span>{it}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                ))}
              </div>

              <div className="bg-white rounded-2xl border border-gray-200 p-5">
                <h2 className="text-lg font-bold text-gray-900 mb-3">{t.resources ?? 'Helpful resources'}</h2>
                <ul className="space-y-2">
                  {config.helpfulResources.map((r) =>
                    r.external ? (
                      <li key={r.href}>
                        <a href={r.href} target="_blank" rel="noopener noreferrer" className="text-dmv-600 hover:text-dmv-800 hover:underline text-sm font-medium">
                          {r.label} ↗
                        </a>
                      </li>
                    ) : (
                      <li key={r.href}>
                        <Link href={r.href} className="text-dmv-600 hover:text-dmv-800 hover:underline text-sm font-medium">
                          {r.label}
                        </Link>
                      </li>
                    ),
                  )}
                </ul>
              </div>
            </aside>

            {/* Main content */}
            <div id="tests" className="scroll-mt-36">
              {config.sections.map((s) => (
                <Section key={s.title} section={s} t={t} />
              ))}

              {config.roadmap && <Roadmap roadmap={config.roadmap} />}

              {/* YouTube embed */}
              {config.youtubeId && (
                <section className="mb-10">
                  <h2 className="text-2xl font-bold text-gray-900 mb-2">
                    {config.youtubeHeading || 'Watch: California DMV Practice Test 2026'}
                  </h2>
                  <p className="text-gray-600 mb-4 text-sm">
                    {config.youtubeSubtitle || '46 real questions with answers and explanations — follow along or use it to study on the go.'}
                  </p>
                  <div className="relative w-full rounded-xl overflow-hidden shadow-lg border border-gray-200" style={{ paddingBottom: '56.25%' }}>
                    <iframe
                      className="absolute inset-0 w-full h-full"
                      src={`https://www.youtube.com/embed/${config.youtubeId}?rel=0&modestbranding=1`}
                      title={config.youtubeTitle || 'California DMV Practice Test 2026 — 46 Questions with Answers'}
                      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                      allowFullScreen
                    />
                  </div>
                </section>
              )}

              {/* FAQ */}
              <section className="mb-10">
                <h2 className="text-2xl font-extrabold text-gray-900 mb-5">{t.faq ?? 'Frequently asked questions'}</h2>
                <div className="space-y-3">
                  {config.faq.map((f) => (
                    <details key={f.q} className="group bg-white rounded-2xl border border-gray-200 p-4 md:p-5">
                      <summary className="font-semibold text-gray-900 cursor-pointer list-none flex justify-between items-center">
                        {f.q}
                        <span className="text-dmv-500 group-open:rotate-180 transition-transform ml-2">▾</span>
                      </summary>
                      <p className="text-gray-700 mt-3 leading-relaxed">{f.a}</p>
                    </details>
                  ))}
                </div>
              </section>

              {/* Related */}
              <section className="bg-white rounded-2xl border border-gray-200 p-6">
                <h2 className="text-lg font-bold text-gray-900 mb-3">{t.keepExploring ?? 'Keep exploring'}</h2>
                <div className="flex flex-wrap gap-2">
                  {config.related.map((r) => (
                    <Link
                      key={r.href}
                      href={r.href}
                      className="inline-flex items-center min-h-[44px] bg-white text-gray-900 border border-gray-300 px-4 rounded-full text-sm font-semibold hover:border-dmv-600 hover:text-dmv-700 transition-colors"
                    >
                      {r.label}
                    </Link>
                  ))}
                </div>
              </section>
            </div>
          </div>
        </div>
      </main>

      <Footer />
      <CookieBanner />
    </>
  );
}
