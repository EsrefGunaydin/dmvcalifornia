import Link from 'next/link';
import { FileText } from 'lucide-react';

export interface PracticeTestCtaConfig {
  /** Bold heading, intent-matched to the article */
  heading: string;
  /** One- or two-sentence pitch */
  blurb: string;
  /** Primary destination (usually a practice-test hub/test) */
  href: string;
  /** Primary button label */
  label: string;
  /** Optional contextual internal links shown as chips below the CTA */
  relatedLinks?: { href: string; label: string }[];
}

/**
 * In-content call-to-action that funnels high-traffic informational blog
 * readers into our practice tests (engagement + return visits + ad RPM), and
 * spreads internal links to related DMV guides. Navy themed to match the
 * other landing pages. Render it from a blog post that defines `testCta`.
 */
export default function PracticeTestCTA({ config }: { config: PracticeTestCtaConfig }) {
  return (
    <aside className="my-8 rounded-2xl bg-dmv-950 text-white p-6 md:p-7 not-prose">
      <div className="flex items-start gap-4">
        <div className="hidden sm:flex flex-shrink-0 items-center justify-center w-12 h-12 rounded-xl bg-white/10 text-white" aria-hidden="true">
          <FileText className="w-6 h-6" />
        </div>
        <div className="flex-1">
          <h2 className="text-xl md:text-2xl font-extrabold text-white mb-1.5">{config.heading}</h2>
          <p className="text-dmv-100 mb-4 leading-relaxed">{config.blurb}</p>
          <Link
            href={config.href}
            className="inline-block bg-primary-600 hover:bg-primary-700 border-2 border-primary-300 text-white font-bold px-6 py-3 rounded-xl transition-colors"
          >
            {config.label}
          </Link>

          {config.relatedLinks && config.relatedLinks.length > 0 && (
            <div className="mt-5 pt-4 border-t border-white/15">
              <p className="text-xs font-semibold uppercase tracking-wide text-dmv-200 mb-2">
                Related DMV guides
              </p>
              <div className="flex flex-wrap gap-2">
                {config.relatedLinks.map((l) => (
                  <Link
                    key={l.href}
                    href={l.href}
                    className="inline-flex items-center min-h-[40px] border border-dmv-400 text-white px-3.5 rounded-full text-sm font-semibold hover:border-white transition-colors"
                  >
                    {l.label}
                  </Link>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </aside>
  );
}
