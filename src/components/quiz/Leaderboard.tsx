'use client';

import { LeaderboardEntry } from '@/types/quiz';
import { useState, useEffect, useCallback } from 'react';
import type { ReactNode } from 'react';
import { Trophy, Medal } from 'lucide-react';

interface LeaderboardProps {
  entries: LeaderboardEntry[];
  quizTitle: string;
  quizId: string | number;
  limit?: number;
}

export default function Leaderboard({ entries, quizTitle, quizId, limit = 10 }: LeaderboardProps) {
  const [showAll, setShowAll] = useState(false);
  // The quiz page is statically cached, so the server-passed `entries` can be a
  // stale build-time snapshot. Fetch the live board client-side and refresh it
  // whenever a new score is submitted (via the 'leaderboard:updated' event).
  const [liveEntries, setLiveEntries] = useState<LeaderboardEntry[]>(entries);

  const refresh = useCallback(async () => {
    try {
      const res = await fetch(
        `/api/leaderboard?quizId=${encodeURIComponent(String(quizId))}`,
        { cache: 'no-store' }
      );
      if (!res.ok) return;
      const data = await res.json();
      if (Array.isArray(data.leaderboard)) {
        setLiveEntries(data.leaderboard);
      }
    } catch {
      // network hiccup — keep whatever we already have
    }
  }, [quizId]);

  useEffect(() => {
    refresh();
    const onUpdate = () => refresh();
    window.addEventListener('leaderboard:updated', onUpdate);
    return () => window.removeEventListener('leaderboard:updated', onUpdate);
  }, [refresh]);

  // Get top entries (sorted by percentage descending)
  const sortedEntries = [...liveEntries]
    .sort((a, b) => {
      if (b.percentage !== a.percentage) {
        return b.percentage - a.percentage;
      }
      // If percentages are equal, earlier date wins
      return new Date(a.completedAt).getTime() - new Date(b.completedAt).getTime();
    });

  const displayedEntries = showAll ? sortedEntries : sortedEntries.slice(0, limit);

  const getMedalElement = (rank: number): ReactNode => {
    if (rank === 1) return <Medal className="w-4 h-4 text-yellow-500" />;
    if (rank === 2) return <Medal className="w-4 h-4 text-gray-400" />;
    if (rank === 3) return <Medal className="w-4 h-4 text-orange-400" />;
    return null;
  };

  const formatDate = (dateString: string) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      // Fixed zone so the server and the browser print the same day
      timeZone: 'America/Los_Angeles',
    });
  };

  if (liveEntries.length === 0) {
    return (
      <div className="bg-white rounded-lg shadow-lg p-6">
        <h2 className="text-xl font-bold text-gray-900 mb-4 flex items-center gap-2">
          <Trophy className="w-5 h-5 text-yellow-500" /> Leaderboard
        </h2>
        <p className="text-gray-500 text-center py-8">
          Be the first to appear on the leaderboard!
        </p>
      </div>
    );
  }

  return (
    <div className="bg-white rounded-lg shadow-lg p-6">
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-xl font-bold text-gray-900 flex items-center gap-2">
          <Trophy className="w-5 h-5 text-yellow-500" /> Leaderboard
        </h2>
        <span className="text-sm text-gray-500">
          {liveEntries.length} {liveEntries.length === 1 ? 'entry' : 'entries'}
        </span>
      </div>

      {/* Leaderboard Table */}
      <div className="space-y-2">
        {/* Header */}
        <div className="grid grid-cols-12 gap-3 px-3 py-2 text-xs font-semibold text-gray-500 uppercase tracking-wider border-b">
          <div className="col-span-2">Rank</div>
          <div className="col-span-4">Name</div>
          <div className="col-span-3 text-center">Score</div>
          <div className="col-span-3 text-right">Date</div>
        </div>

        {/* Entries */}
        {displayedEntries.map((entry, index) => {
          const rank = index + 1;
          const isTopThree = rank <= 3;

          return (
            <div
              key={entry.id}
              className={`grid grid-cols-12 gap-3 px-3 py-3 rounded-lg transition-colors ${
                isTopThree
                  ? 'bg-gradient-to-r from-yellow-50 to-orange-50 border border-yellow-200'
                  : 'hover:bg-gray-50'
              }`}
            >
              {/* Rank */}
              <div className="col-span-2 flex items-center">
                <span className={`text-sm font-bold ${
                  isTopThree ? 'text-orange-600' : 'text-gray-600'
                }`}>
                  {getMedalElement(rank) ?? `#${rank}`}
                </span>
              </div>

              {/* Name */}
              <div className="col-span-4 flex items-center">
                <span className={`text-sm font-medium truncate ${
                  isTopThree ? 'text-gray-900' : 'text-gray-700'
                }`}>
                  {entry.name}
                </span>
              </div>

              {/* Score */}
              <div className="col-span-3 flex items-center justify-center">
                <span
                  className={`text-sm font-bold cursor-help ${
                    entry.percentage >= 90 ? 'text-green-600' :
                    entry.percentage >= 80 ? 'text-blue-600' :
                    entry.percentage >= 70 ? 'text-yellow-600' :
                    'text-gray-600'
                  }`}
                  title={`${entry.points} pts`}
                >
                  {entry.percentage.toFixed(1)}%
                </span>
              </div>

              {/* Date */}
              <div className="col-span-3 flex items-center justify-end">
                <span className="text-xs text-gray-500" title={formatDate(entry.completedAt)}>
                  {formatDate(entry.completedAt)}
                </span>
              </div>
            </div>
          );
        })}
      </div>

      {/* Show More/Less Button */}
      {entries.length > limit && (
        <div className="mt-4 text-center">
          <button
            onClick={() => setShowAll(!showAll)}
            className="text-primary hover:text-primary-600 font-medium text-sm transition-colors"
          >
            {showAll ? 'Show Less' : `Show All ${entries.length} Entries`}
          </button>
        </div>
      )}

      {/* Stats Summary */}
      <div className="mt-6 pt-6 border-t grid grid-cols-3 gap-2">
        <div className="text-center">
          <div className="text-xl font-bold text-gray-900 whitespace-nowrap">
            {sortedEntries[0]?.percentage.toFixed(1)}%
          </div>
          <div className="text-xs text-gray-500 mt-1 leading-tight">Highest<br/>Score</div>
        </div>
        <div className="text-center">
          <div className="text-xl font-bold text-gray-900 whitespace-nowrap">
            {(entries.reduce((sum, e) => sum + e.percentage, 0) / entries.length).toFixed(1)}%
          </div>
          <div className="text-xs text-gray-500 mt-1 leading-tight">Average<br/>Score</div>
        </div>
        <div className="text-center">
          <div className="text-xl font-bold text-gray-900">
            {entries.length}
          </div>
          <div className="text-xs text-gray-500 mt-1 leading-tight">Total<br/>Attempts</div>
        </div>
      </div>
    </div>
  );
}
