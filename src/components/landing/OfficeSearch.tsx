'use client';

import { useMemo, useState } from 'react';
import Link from 'next/link';
import { Search, MapPin } from 'lucide-react';

interface OfficeLite {
  name: string;
  slug: string;
  address: string;
}

/** Type-ahead office finder for the DMV offices hero: matches city, street or ZIP. */
export default function OfficeSearch({ offices }: { offices: OfficeLite[] }) {
  const [query, setQuery] = useState('');
  const q = query.trim().toLowerCase();

  // A ZIP code rarely equals an office's own ZIP, so a full ZIP with no exact
  // hit falls back to offices sharing its first three digits (same postal area).
  const { matches, nearby } = useMemo(() => {
    if (q.length < 2) return { matches: [] as OfficeLite[], nearby: false };
    const zipOf = (o: OfficeLite) => o.address.match(/\b(\d{5})(?:-\d{4})?\s*$/)?.[1] ?? '';
    if (/^\d+$/.test(q)) {
      const exact = offices.filter((o) => zipOf(o).startsWith(q));
      if (exact.length > 0 || q.length < 5) return { matches: exact.slice(0, 6), nearby: false };
      const area = offices.filter((o) => zipOf(o).startsWith(q.slice(0, 3)));
      return { matches: area.slice(0, 6), nearby: area.length > 0 };
    }
    return {
      matches: offices.filter((o) => `${o.name} ${o.address}`.toLowerCase().includes(q)).slice(0, 6),
      nearby: false,
    };
  }, [offices, q]);

  return (
    <div className="w-full max-w-xl">
      <label htmlFor="office-search" className="sr-only">Find an office by city or ZIP code</label>
      <div className="relative">
        <Search className="w-5 h-5 text-gray-500 absolute left-4 top-1/2 -translate-y-1/2 pointer-events-none" aria-hidden="true" />
        <input
          id="office-search"
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="City or ZIP code"
          autoComplete="off"
          className="w-full min-h-[52px] pl-12 pr-4 rounded-xl border-2 border-white bg-white text-gray-900 text-lg placeholder:text-gray-500 focus:outline-none focus:border-primary-300"
        />
      </div>
      <div aria-live="polite">
        {q.length >= 2 && (
          <ul className="mt-2 bg-white text-gray-900 rounded-xl overflow-hidden divide-y divide-gray-200 shadow-xl">
            {matches.length === 0 && (
              <li className="px-4 py-3 text-gray-700">No office matches that. Try a nearby city, or browse by region below.</li>
            )}
            {nearby && (
              <li className="px-4 py-2 text-sm font-semibold text-gray-600 bg-gray-50">No office in that ZIP code. Offices in the same area:</li>
            )}
            {matches.map((o) => (
              <li key={o.slug}>
                <Link href={`/${o.slug}`} className="flex items-start gap-3 px-4 py-3 hover:bg-dmv-50">
                  <MapPin className="w-5 h-5 text-dmv-700 flex-shrink-0 mt-0.5" aria-hidden="true" />
                  <span>
                    <span className="block font-bold">{o.name} DMV</span>
                    <span className="block text-sm text-gray-600">{o.address}</span>
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}
