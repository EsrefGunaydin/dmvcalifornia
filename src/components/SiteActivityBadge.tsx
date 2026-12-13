'use client';

import { useEffect, useState } from 'react';

// Initials of the reviewers quoted in the homepage testimonials, shown as a
// small avatar stack next to the count.
const AVATARS = [
  { initials: 'MG', color: 'bg-orange-100 text-orange-700' },
  { initials: 'WL', color: 'bg-blue-100 text-blue-700' },
  { initials: 'JT', color: 'bg-green-100 text-green-700' },
];

interface SiteStats {
  peoplePracticed: number;
}

/**
 * Real, site-wide view count (base estimate + live tracked views), not a
 * randomized or synthetic figure, and not based on leaderboard submissions
 * (that form is opt-in and most people who finish a test skip it, so it
 * would undercount real activity). Renders nothing until the numbers load
 * so there's no placeholder/fake value shown, and nothing at all if the
 * count is too low to be a meaningful signal.
 */
export default function SiteActivityBadge() {
  const [stats, setStats] = useState<SiteStats | null>(null);

  useEffect(() => {
    let cancelled = false;
    fetch('/api/stats/site')
      .then((res) => (res.ok ? res.json() : null))
      .then((data) => {
        if (!cancelled && data) setStats(data);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, []);

  if (!stats || stats.peoplePracticed < 50) return null;

  return (
    <div className="inline-flex items-center gap-3 bg-white/85 backdrop-blur-sm border border-white text-gray-800 text-xs sm:text-base font-medium pl-2 pr-4 py-1.5 rounded-full shadow-sm whitespace-nowrap">
      <span className="flex -space-x-2 flex-shrink-0" aria-hidden="true">
        {AVATARS.map((a) => (
          <span
            key={a.initials}
            className={`w-7 h-7 rounded-full ring-2 ring-white flex items-center justify-center text-[10px] font-bold ${a.color}`}
          >
            {a.initials}
          </span>
        ))}
      </span>
      <span className="leading-none">
        <span className="font-bold text-gray-900">{stats.peoplePracticed.toLocaleString()}+</span> people have practiced our tests
      </span>
    </div>
  );
}
