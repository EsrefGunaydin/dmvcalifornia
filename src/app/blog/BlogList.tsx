'use client';

import { Fragment, useState, useMemo, useEffect } from 'react';
import Link from 'next/link';
import MultiplexAd from '@/components/MultiplexAd';
import { Search, ArrowRight } from 'lucide-react';

type BlogPost = {
  id: number;
  title: string;
  slug: string;
  excerpt: string;
  publishedAt: string;
  updatedAt?: string;
  author: string;
  tags?: string[];
  image?: string | null;
  lang?: string;
  views?: number;
};

type SortOption = 'popular' | 'unpopular' | 'newest' | 'oldest';

const SORT_LABELS: Record<SortOption, string> = {
  popular: 'Most viewed',
  unpopular: 'Least viewed',
  newest: 'Newest',
  oldest: 'Oldest',
};

// Flag and label per language code. Posts with no `lang` set are English.
const LANGUAGE_META: Record<string, { flag: string; label: string }> = {
  en: { flag: '🇺🇸', label: 'English' },
  es: { flag: '🇪🇸', label: 'Español' },
  tr: { flag: '🇹🇷', label: 'Türkçe' },
  zh: { flag: '🇨🇳', label: '中文' },
  ar: { flag: '🇸🇦', label: 'العربية' },
  hy: { flag: '🇦🇲', label: 'Հայերեն' },
  fa: { flag: '🇮🇷', label: 'فارسی' },
  pa: { flag: '🇮🇳', label: 'ਪੰਜਾਬੀ' },
  ru: { flag: '🇷🇺', label: 'Русский' },
  tl: { flag: '🇵🇭', label: 'Tagalog' },
  vi: { flag: '🇻🇳', label: 'Tiếng Việt' },
  ko: { flag: '🇰🇷', label: '한국어' },
  hi: { flag: '🇮🇳', label: 'हिन्दी' },
};

const TOP_TAGS = 8;
const PAGE_SIZE = 12;

function formatDate(date: string): string {
  // Older posts store "2017-09-27 11:19:07" with no zone, so use the day only
  return new Date(`${date.slice(0, 10)}T00:00:00Z`).toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
    // Fixed zone so the server and the browser print the same day
    timeZone: 'UTC',
  });
}

/** Date line on a card. Old publish dates only show when sorting by date. */
function dateLabel(post: BlogPost, sortBy: SortOption): string | null {
  if (sortBy === 'newest' || sortBy === 'oldest') return formatDate(post.publishedAt);
  if (post.updatedAt && post.updatedAt.slice(0, 10) > post.publishedAt.slice(0, 10)) return `Updated ${formatDate(post.updatedAt)}`;
  return post.publishedAt >= '2025' ? formatDate(post.publishedAt) : null;
}

function chipClass(active: boolean): string {
  return `inline-flex items-center gap-2 min-h-[44px] px-4 rounded-full border text-[15px] font-semibold transition-colors ${
    active
      ? 'bg-dmv-950 border-dmv-950 text-white'
      : 'bg-white border-gray-300 text-gray-900 hover:border-dmv-600 hover:text-dmv-700'
  }`;
}

function getPostLang(post: BlogPost): string {
  return post.lang || 'en';
}

export default function BlogList({ posts }: { posts: BlogPost[] }) {
  const [selectedTag, setSelectedTag] = useState<string>('all');
  const [selectedLang, setSelectedLang] = useState<string>('all');
  const [sortBy, setSortBy] = useState<SortOption>('popular');
  const [showAllTags, setShowAllTags] = useState(false);
  const [searchQuery, setSearchQuery] = useState<string>('');
  const [visibleCount, setVisibleCount] = useState(PAGE_SIZE);
  const [liveViews, setLiveViews] = useState<Record<string, number>>({});

  // Live view counts (MongoDB) are more current than the static snapshot
  // baked into blog_posts.json at build time, so prefer them once loaded.
  useEffect(() => {
    fetch('/api/blog-views')
      .then(res => (res.ok ? res.json() : null))
      .then(data => {
        if (data?.views) setLiveViews(data.views);
      })
      .catch(() => {});
  }, []);

  // A new filter starts from the top of its own results
  useEffect(() => setVisibleCount(PAGE_SIZE), [selectedTag, selectedLang, sortBy, searchQuery]);

  const getViews = (post: BlogPost): number => liveViews[post.slug] ?? post.views ?? 0;

  // Get all unique tags
  const allTags = useMemo(() => {
    const tags = new Set<string>();
    posts.forEach(post => {
      post.tags?.forEach(tag => tags.add(tag));
    });
    return Array.from(tags).sort();
  }, [posts]);

  // Topics with how many posts carry them, most used first
  const tagCounts = useMemo(() => {
    const counts = new Map<string, number>();
    posts.forEach(post => post.tags?.forEach(tag => counts.set(tag, (counts.get(tag) || 0) + 1)));
    return Array.from(counts, ([tag, count]) => ({ tag, count })).sort((x, y) => y.count - x.count || x.tag.localeCompare(y.tag));
  }, [posts]);
  const visibleTags = showAllTags
    ? tagCounts
    : tagCounts.filter((t, i) => i < TOP_TAGS || t.tag === selectedTag);

  // Get all unique languages present in the post set
  const allLangs = useMemo(() => {
    const langs = new Set<string>();
    posts.forEach(post => langs.add(getPostLang(post)));
    return Array.from(langs).sort((a, b) => {
      if (a === 'en') return -1;
      if (b === 'en') return 1;
      return (LANGUAGE_META[a]?.label || a).localeCompare(LANGUAGE_META[b]?.label || b);
    });
  }, [posts]);

  // Filter and sort posts
  const filteredPosts = useMemo(() => {
    let filtered = posts;

    // Filter by search query
    if (searchQuery.trim()) {
      const query = searchQuery.toLowerCase();
      filtered = filtered.filter(post => {
        const searchableText = `${post.title} ${post.excerpt} ${post.tags?.join(' ') ?? ''}`.toLowerCase();
        return searchableText.includes(query);
      });
    }

    // Filter by tag
    if (selectedTag !== 'all') {
      filtered = filtered.filter(post => post.tags?.includes(selectedTag));
    }

    // Filter by language
    if (selectedLang !== 'all') {
      filtered = filtered.filter(post => getPostLang(post) === selectedLang);
    }

    // Sort
    filtered = [...filtered].sort((a, b) => {
      if (sortBy === 'popular' || sortBy === 'unpopular') {
        const viewsA = getViews(a);
        const viewsB = getViews(b);
        return sortBy === 'popular' ? viewsB - viewsA : viewsA - viewsB;
      }
      const dateA = new Date(a.publishedAt).getTime();
      const dateB = new Date(b.publishedAt).getTime();
      return sortBy === 'newest' ? dateB - dateA : dateA - dateB;
    });

    return filtered;
  }, [posts, selectedTag, selectedLang, sortBy, searchQuery, liveViews]);

  return (
    <>
      {/* Search, topics, language and sort: always visible, no toggles */}
      <section className="bg-white border-b border-gray-200">
        <div className="container mx-auto px-4 py-5">
          <div className="max-w-6xl mx-auto flex flex-col gap-4">
            <div className="flex flex-col md:flex-row gap-3">
              <div className="relative flex-1">
                <label htmlFor="blog-search" className="sr-only">Search articles</label>
                <Search className="w-5 h-5 text-gray-500 absolute left-4 top-1/2 -translate-y-1/2 pointer-events-none" aria-hidden="true" />
                <input
                  id="blog-search"
                  type="search"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder={`Search ${posts.length} articles`}
                  className="w-full min-h-[50px] pl-12 pr-4 border-2 border-gray-400 rounded-xl text-gray-900 placeholder:text-gray-500 focus:outline-none focus:border-dmv-700"
                />
              </div>
              <div className="flex gap-3">
                <label className="sr-only" htmlFor="blog-lang">Language</label>
                <select
                  id="blog-lang"
                  value={selectedLang}
                  onChange={(e) => setSelectedLang(e.target.value)}
                  className="flex-1 md:flex-none min-h-[50px] px-3 border-2 border-gray-300 rounded-xl bg-white text-gray-900 font-semibold"
                >
                  <option value="all">All languages</option>
                  {allLangs.map((lang) => (
                    <option key={lang} value={lang}>{LANGUAGE_META[lang]?.label || lang}</option>
                  ))}
                </select>
                <label className="sr-only" htmlFor="blog-sort">Sort by</label>
                <select
                  id="blog-sort"
                  value={sortBy}
                  onChange={(e) => setSortBy(e.target.value as SortOption)}
                  className="flex-1 md:flex-none min-h-[50px] px-3 border-2 border-gray-300 rounded-xl bg-white text-gray-900 font-semibold"
                >
                  {(Object.keys(SORT_LABELS) as SortOption[]).map((opt) => (
                    <option key={opt} value={opt}>{SORT_LABELS[opt]}</option>
                  ))}
                </select>
              </div>
            </div>

            <div className="flex flex-wrap gap-2" role="group" aria-label="Topics">
              <button
                type="button"
                onClick={() => setSelectedTag('all')}
                aria-pressed={selectedTag === 'all'}
                className={chipClass(selectedTag === 'all')}
              >
                All <span className={selectedTag === 'all' ? 'text-dmv-200 font-medium' : 'text-gray-600 font-medium'}>{posts.length}</span>
              </button>
              {visibleTags.map(({ tag, count }) => (
                <button
                  key={tag}
                  type="button"
                  onClick={() => setSelectedTag(tag)}
                  aria-pressed={selectedTag === tag}
                  className={chipClass(selectedTag === tag)}
                >
                  {tag} <span className={selectedTag === tag ? 'text-dmv-200 font-medium' : 'text-gray-600 font-medium'}>{count}</span>
                </button>
              ))}
              {tagCounts.length > TOP_TAGS && (
                <button
                  type="button"
                  onClick={() => setShowAllTags((v) => !v)}
                  aria-expanded={showAllTags}
                  className="inline-flex items-center min-h-[44px] px-3 text-sm font-bold text-dmv-700 hover:text-dmv-950"
                >
                  {showAllTags ? 'Fewer topics' : `All ${tagCounts.length} topics`}
                </button>
              )}
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-gray-600">
              <span>
                Showing <strong className="text-gray-900">{Math.min(visibleCount, filteredPosts.length)}</strong> of {filteredPosts.length} articles, {SORT_LABELS[sortBy].toLowerCase()} first
              </span>
              {(selectedTag !== 'all' || selectedLang !== 'all' || searchQuery) && (
                <button
                  type="button"
                  onClick={() => {
                    setSelectedTag('all');
                    setSelectedLang('all');
                    setSearchQuery('');
                  }}
                  className="font-bold text-dmv-700 hover:text-dmv-950 underline"
                >
                  Clear filters
                </button>
              )}
            </div>
          </div>
        </div>
      </section>

      {/* Blog Posts Grid */}
      <section className="container mx-auto px-4 py-10">
        <div className="max-w-6xl mx-auto">
        {filteredPosts.length === 0 ? (
          <div className="text-center py-12">
            <p className="text-gray-600 text-lg">No articles found with the selected filters.</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filteredPosts.map((post, index) => {
              const firstImage = post.image;
              const date = dateLabel(post, sortBy);

              return (
                <Fragment key={post.id}>
                  <article
                    // Later cards stay in the page (hidden) so their links can still be found
                    className={`bg-white rounded-2xl border border-gray-200 hover:border-gray-400 transition-colors overflow-hidden group flex-col ${index < visibleCount ? 'flex' : 'hidden'}`}
                  >
                  {/* Post Hero Image */}
                  {firstImage ? (
                    <div className="h-44 overflow-hidden">
                      <img
                        src={firstImage}
                        alt={post.title}
                        loading={index < 3 ? undefined : 'lazy'}
                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                      />
                    </div>
                  ) : (
                    <div className="h-44 bg-dmv-100 flex items-center justify-center">
                      <svg
                        className="w-14 h-14 text-dmv-400"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                        />
                      </svg>
                    </div>
                  )}

                  <div className="p-5 flex flex-col flex-1">
                    {/* Tags */}
                    {post.tags && post.tags.length > 0 && (
                      <div className="flex flex-wrap gap-2 mb-3">
                        {post.tags.slice(0, 2).map(tag => (
                          <span
                            key={tag}
                            className="text-xs px-2.5 py-1 bg-dmv-100 text-dmv-950 rounded-full font-bold"
                          >
                            {tag}
                          </span>
                        ))}
                      </div>
                    )}

                    {/* Date */}
                    {date && <span className="text-sm text-gray-600 block mb-2">{date}</span>}

                    {/* Title */}
                    <h2 className="text-lg font-bold text-gray-900 mb-2 leading-snug group-hover:text-dmv-700 transition-colors line-clamp-3">
                      <Link href={`/${post.slug}`}>
                        {post.title}
                      </Link>
                    </h2>

                    {/* Excerpt */}
                    <p className="text-gray-600 text-[15px] mb-4 line-clamp-3">
                      {post.excerpt}
                    </p>

                    {/* Author and Read More */}
                    <div className="flex items-center justify-between mt-auto">
                      <span className="text-sm text-gray-600">By {post.author}</span>
                      <Link
                        href={`/${post.slug}`}
                        className="inline-flex items-center text-dmv-700 font-bold hover:text-dmv-950 transition-colors"
                      >
                        Read
                        <svg
                          className="w-4 h-4 ml-1"
                          fill="none"
                          stroke="currentColor"
                          viewBox="0 0 24 24"
                        >
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2}
                            d="M9 5l7 7-7 7"
                          />
                        </svg>
                      </Link>
                    </div>
                  </div>
                </article>

                {/* Practice test band after the first row */}
                {index === 2 && (
                  <div className="lg:col-span-3 md:col-span-2 rounded-2xl bg-dmv-950 text-white p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                    <div>
                      <p className="text-xl font-extrabold">Studying for the written test?</p>
                      <p className="text-dmv-100 mt-1">Free practice tests in 13 languages. No signup.</p>
                    </div>
                    <Link
                      href="/practice-test"
                      className="flex-shrink-0 inline-flex items-center justify-center gap-2 bg-primary-600 hover:bg-primary-700 border-2 border-primary-300 text-white font-bold py-3 px-6 rounded-xl transition-colors"
                    >
                      Take a practice test <ArrowRight className="w-5 h-5" />
                    </Link>
                  </div>
                )}

                {/* Insert Multiplex Ad after 6th card */}
                {index === 5 && (
                  <div className="lg:col-span-3 md:col-span-2">
                    <MultiplexAd />
                  </div>
                )}
              </Fragment>
              );
            })}
          </div>
        )}
        {visibleCount < filteredPosts.length && (
          <div className="text-center mt-8">
            <button
              type="button"
              onClick={() => setVisibleCount((n) => n + PAGE_SIZE)}
              className="inline-flex items-center justify-center min-h-[48px] px-6 rounded-xl bg-white border-2 border-gray-300 hover:border-dmv-700 text-dmv-950 font-bold transition-colors"
            >
              Show more articles
            </button>
          </div>
        )}
        </div>
      </section>
    </>
  );
}
