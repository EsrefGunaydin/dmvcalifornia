'use client';

import { useState } from 'react';
import Link from 'next/link';
import { ArrowRight } from 'lucide-react';

interface SampleQuestionProps {
  question: string;
  options: string[];
  correctAnswer: number;
  explanation?: string;
  /** Where "continue" goes: the full quiz this question comes from. */
  href: string;
  source: string;
}

/**
 * One real question from the linked quiz, answerable in place. Sits in the
 * hero of topic landing pages so a visitor has started the test before they
 * have decided to.
 */
export default function SampleQuestion({ question, options, correctAnswer, explanation, href, source }: SampleQuestionProps) {
  const [picked, setPicked] = useState<number | null>(null);
  const answered = picked !== null;

  const pick = (i: number) => {
    if (answered) return;
    setPicked(i);
    if (typeof window.gtag === 'function') {
      window.gtag('event', 'sample_question_answer', { source, correct: i === correctAnswer });
    }
  };

  return (
    <div className="bg-white text-gray-900 rounded-2xl p-6 shadow-2xl flex flex-col gap-3.5">
      <p className="text-xs font-bold uppercase tracking-wider text-primary-700">Try one now</p>
      <h2 className="text-lg font-bold leading-snug">{question}</h2>
      <div className="flex flex-col gap-2.5">
        {options.map((label, i) => {
          const isCorrect = answered && i === correctAnswer;
          const isWrongPick = answered && i === picked && i !== correctAnswer;
          const state = isCorrect
            ? 'border-green-700 bg-green-100'
            : isWrongPick
              ? 'border-red-700 bg-red-100'
              : 'border-gray-300 bg-white hover:border-dmv-600';
          return (
            <button
              key={i}
              type="button"
              onClick={() => pick(i)}
              disabled={answered}
              className={`w-full min-h-[52px] flex items-center justify-between gap-3 text-left px-4 py-3 rounded-xl border-2 font-semibold transition-colors disabled:cursor-default ${state}`}
            >
              <span>{label}</span>
              {isCorrect && <span className="text-xs font-bold text-green-900 flex-shrink-0">Correct</span>}
              {isWrongPick && <span className="text-xs font-bold text-red-900 flex-shrink-0">Your answer</span>}
            </button>
          );
        })}
      </div>
      {answered && (
        <div className="border-t border-gray-200 pt-3.5 flex flex-col gap-2.5" aria-live="polite">
          <p className="font-bold">{picked === correctAnswer ? 'Correct.' : 'Not quite.'}</p>
          {explanation && <p className="text-[15px] leading-relaxed text-gray-700">{explanation}</p>}
          <Link
            href={href}
            className="self-start inline-flex items-center gap-2 bg-primary-600 hover:bg-primary-700 text-white font-bold px-5 py-3 rounded-xl transition-colors"
          >
            Continue with the full test <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
      )}
    </div>
  );
}
