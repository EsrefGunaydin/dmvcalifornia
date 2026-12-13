'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import { ArrowRight, RotateCcw } from 'lucide-react';
import type { QuizResult } from '@/types/quiz';

/**
 * Shown only to returning visitors who have missed questions saved in this
 * browser (the same 'quiz-results' data the wrong-answers page reads).
 */
export default function ReviewMistakesStrip() {
  const [missed, setMissed] = useState(0);

  useEffect(() => {
    try {
      const raw = localStorage.getItem('quiz-results');
      if (!raw) return;
      const results: QuizResult[] = JSON.parse(raw);
      const seen = new Set<string>();
      for (const result of results) {
        for (const ans of result.answers || []) {
          if (!ans.isCorrect) seen.add(`${result.quizId}:${ans.questionId}`);
        }
      }
      setMissed(seen.size);
    } catch {
      // Unreadable storage: show nothing.
    }
  }, []);

  if (missed === 0) return null;

  return (
    <section className="rounded-2xl bg-dmv-950 text-white p-5 md:p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
      <div className="flex items-center gap-4 min-w-0">
        <span className="flex-shrink-0 w-11 h-11 rounded-xl bg-white/10 flex items-center justify-center">
          <RotateCcw className="w-5 h-5" aria-hidden="true" />
        </span>
        <div className="min-w-0">
          <h2 className="text-lg font-bold">
            Welcome back. You have {missed} missed {missed === 1 ? 'question' : 'questions'} to review.
          </h2>
          <p className="text-sm text-dmv-200 mt-0.5">Retry them until every one is right.</p>
        </div>
      </div>
      <Link
        href="/practice-test/wrong-answers"
        className="flex-shrink-0 inline-flex items-center justify-center gap-2 bg-white text-dmv-950 font-bold px-5 py-3 rounded-xl hover:bg-dmv-100 transition-colors"
      >
        Review your mistakes <ArrowRight className="w-4 h-4" />
      </Link>
    </section>
  );
}
