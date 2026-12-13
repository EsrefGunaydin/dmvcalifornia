import Link from 'next/link';
import type { ReactNode } from 'react';
import { ArrowRight } from 'lucide-react';

// Shared pieces for the landing pages (practice hub, topic tests, language
// hubs, blog, offices, handbook, games, videos, app). One look everywhere:
// navy hero, orange primary action, white cards on gray-50.

export const btnPrimary =
  'inline-flex items-center justify-center gap-2 bg-primary-600 hover:bg-primary-700 border-2 border-primary-300 text-white font-bold py-3 px-6 rounded-xl text-base md:text-lg transition-colors shadow-lg shadow-primary/20';
export const btnOnNavy =
  'inline-flex items-center justify-center gap-2 border-2 border-dmv-300 hover:border-white text-white font-bold py-3 px-6 rounded-xl text-base md:text-lg transition-colors';
export const btnWhite =
  'inline-flex items-center justify-center gap-2 bg-white hover:bg-dmv-50 border-2 border-gray-300 text-dmv-950 font-bold py-3 px-6 rounded-xl text-base md:text-lg transition-colors';
export const card =
  'bg-white rounded-2xl border border-gray-200 hover:border-gray-400 transition-colors';
export const tag =
  'inline-block text-xs font-bold px-2.5 py-1 rounded-full';

export interface Crumb {
  label: string;
  href?: string;
}

export function Crumbs({ items, tone = 'navy' }: { items: Crumb[]; tone?: 'navy' | 'light' }) {
  const text = tone === 'navy' ? 'text-dmv-200' : 'text-gray-600';
  const link = tone === 'navy' ? 'underline hover:text-white' : 'text-dmv-700 hover:underline';
  return (
    <nav aria-label="Breadcrumb" className={`text-sm font-semibold ${text}`}>
      {items.map((c, i) => (
        <span key={c.label}>
          {i > 0 && <span className="mx-1.5" aria-hidden="true">/</span>}
          {c.href ? <Link href={c.href} className={link}>{c.label}</Link> : <span>{c.label}</span>}
        </span>
      ))}
    </nav>
  );
}

interface NavyHeroProps {
  crumbs?: Crumb[];
  eyebrow?: ReactNode;
  title: ReactNode;
  lead?: ReactNode;
  actions?: ReactNode;
  note?: ReactNode;
  /** Optional card on the right (test facts, a sample question, study steps). */
  aside?: ReactNode;
  children?: ReactNode;
  className?: string;
}

export function NavyHero({ crumbs, eyebrow, title, lead, actions, note, aside, children, className = '' }: NavyHeroProps) {
  return (
    <section className={`bg-dmv-950 text-white ${className}`}>
      <div className="container mx-auto px-4 py-10 md:py-14">
        <div className="max-w-6xl mx-auto flex flex-col lg:flex-row lg:items-center gap-8 lg:gap-10">
          <div className="flex-1 min-w-0 flex flex-col items-start gap-4">
            {crumbs && <Crumbs items={crumbs} />}
            {eyebrow}
            <h1 className="text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight leading-[1.1]">{title}</h1>
            {lead && <p className="text-lg md:text-xl text-dmv-100 leading-relaxed max-w-2xl">{lead}</p>}
            {children}
            {actions && <div className="flex flex-wrap gap-3">{actions}</div>}
            {note && <p className="text-sm text-dmv-200">{note}</p>}
          </div>
          {aside && <div className="w-full lg:w-[400px] flex-shrink-0">{aside}</div>}
        </div>
      </div>
    </section>
  );
}

/** White card used on the right of a navy hero. */
export function HeroCard({ children, className = '' }: { children: ReactNode; className?: string }) {
  return (
    <div className={`bg-white text-gray-900 rounded-2xl p-6 shadow-2xl ${className}`}>{children}</div>
  );
}

export function SectionHeading({ title, sub, className = '' }: { title: ReactNode; sub?: ReactNode; className?: string }) {
  return (
    <div className={className}>
      <h2 className="text-2xl font-extrabold text-gray-900">{title}</h2>
      {sub && <p className="text-gray-600 mt-1">{sub}</p>}
    </div>
  );
}

interface CtaBandProps {
  title: string;
  text?: string;
  href: string;
  label: string;
  tone?: 'light' | 'navy';
  external?: boolean;
  className?: string;
}

export function CtaBand({ title, text, href, label, tone = 'light', external, className = '' }: CtaBandProps) {
  const shell =
    tone === 'navy'
      ? 'bg-dmv-950 text-white'
      : 'bg-white border-2 border-primary text-gray-900';
  const body = tone === 'navy' ? 'text-dmv-100' : 'text-gray-600';
  const inner = (
    <>
      {label} <ArrowRight className="w-5 h-5 flex-shrink-0" />
    </>
  );
  return (
    <section className={`rounded-2xl p-6 md:p-7 flex flex-col sm:flex-row sm:items-center justify-between gap-4 ${shell} ${className}`}>
      <div className="min-w-0">
        <h2 className="text-xl md:text-2xl font-extrabold">{title}</h2>
        {text && <p className={`mt-1 ${body}`}>{text}</p>}
      </div>
      {external ? (
        <a href={href} target="_blank" rel="noopener noreferrer" className={`${btnPrimary} flex-shrink-0`}>{inner}</a>
      ) : (
        <Link href={href} className={`${btnPrimary} flex-shrink-0`}>{inner}</Link>
      )}
    </section>
  );
}

interface IconCardProps {
  href: string;
  icon: ReactNode;
  title: ReactNode;
  desc?: ReactNode;
  tone?: 'blue' | 'orange' | 'green';
}

const TONES = {
  blue: 'bg-dmv-100 text-dmv-700',
  orange: 'bg-primary-100 text-primary-700',
  green: 'bg-green-100 text-green-800',
};

/** Compact link card with a colored icon tile. */
export function IconCard({ href, icon, title, desc, tone = 'blue' }: IconCardProps) {
  return (
    <Link href={href} className={`${card} flex items-start gap-3.5 p-4`}>
      <span className={`flex-shrink-0 w-11 h-11 rounded-xl flex items-center justify-center ${TONES[tone]}`}>{icon}</span>
      <span className="min-w-0">
        <span className="flex items-center gap-2 font-bold text-gray-900">{title}</span>
        {desc && <span className="block text-sm text-gray-600 mt-0.5 leading-snug">{desc}</span>}
      </span>
    </Link>
  );
}
