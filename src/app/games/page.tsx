import { Metadata } from 'next';
import Link from 'next/link';
import Header from '@/components/Header';
import Footer from '@/components/Footer';
import CookieBanner from '@/components/CookieBanner';
import { ArrowRight } from 'lucide-react';
import { SectionHeading, CtaBand, btnPrimary, tag } from '@/components/landing/ui';

const SITE_URL = 'https://dmvcalifornia.us';

export const metadata: Metadata = {
  title: 'DMV Games — Learn California Traffic Rules by Playing',
  description: 'Free games that teach California DMV rules: Right-of-Way Puzzle, DMVordle, Road Sign Memory Match, and a Brake Reaction Test.',
  alternates: { canonical: `${SITE_URL}/games` },
  openGraph: {
    title: 'DMV Games — Learn California Traffic Rules by Playing',
    description: 'Free games that teach California DMV rules: Right-of-Way Puzzle, DMVordle, Road Sign Memory Match, and a Brake Reaction Test.',
    url: `${SITE_URL}/games`,
    type: 'website',
    siteName: 'DMV California',
  },
};

// Small pictures of what you actually do in each game, drawn with plain
// markup so there is nothing extra to download.
function WordTiles() {
  return (
    <span className="flex gap-1.5">
      {'YIELD'.split('').map((ch, i) => (
        <span
          key={ch}
          className={`w-11 h-[52px] rounded-lg text-white font-extrabold text-2xl flex items-center justify-center ${i === 2 ? 'bg-primary-600' : 'bg-dmv-950'}`}
        >
          {ch}
        </span>
      ))}
    </span>
  );
}

function MatchCards() {
  // 'stop' and 'warn' are the two face-up signs; the rest are face down.
  const cells = ['', 'stop', '', '', 'warn', '', 'stop', ''];
  return (
    <span className="grid grid-cols-4 gap-1.5">
      {cells.map((c, i) => (
        <span key={i} className={`w-[50px] h-[60px] rounded-lg flex items-center justify-center ${c ? 'bg-white' : 'bg-dmv-950'}`}>
          {c === 'stop' && (
            <span className="w-[30px] h-[30px] bg-red-600 [clip-path:polygon(30%_0,70%_0,100%_30%,100%_70%,70%_100%,30%_100%,0_70%,0_30%)]" />
          )}
          {c === 'warn' && <span className="w-[26px] h-[26px] bg-yellow-400 rotate-45 rounded-[3px]" />}
        </span>
      ))}
    </span>
  );
}

function TapTarget() {
  return (
    <span className="w-[110px] h-[110px] rounded-full bg-green-700 text-white font-extrabold text-xl flex items-center justify-center ring-[10px] ring-green-700/20">
      TAP
    </span>
  );
}

function Intersection() {
  const car = 'absolute rounded-md text-white font-extrabold text-sm flex items-center justify-center';
  return (
    <div aria-hidden="true" className="relative w-full max-w-[300px] h-60 bg-dmv-800 rounded-2xl overflow-hidden flex-shrink-0">
      <span className="absolute inset-x-0 top-[85px] h-[70px] bg-slate-600" />
      <span className="absolute inset-y-0 left-1/2 -translate-x-1/2 w-[70px] bg-slate-600" />
      <span className="absolute inset-x-0 top-[119px] border-t-2 border-dashed border-slate-200" />
      <span className={`${car} left-6 top-[126px] w-[46px] h-6 bg-primary-600`}>1</span>
      <span className={`${car} left-[calc(50%+3px)] top-3.5 w-[26px] h-11 bg-green-700`}>2</span>
      <span className={`${car} right-6 top-[90px] w-[46px] h-6 bg-yellow-600`}>3</span>
    </div>
  );
}

const DAILY_GAMES = [
  {
    href: '/games/dmvordle',
    title: 'DMVordle',
    description: 'Guess the 5-letter DMV word in 6 tries. All words are traffic and driving related: YIELD, MERGE, BRAKE and 80+ more. Share your results.',
    picture: <WordTiles />,
    cta: "Guess today's word",
  },
  {
    href: '/games/sign-match',
    title: 'Road Sign Memory Match',
    description: 'Flip cards to match each California road sign with its meaning. Same 8 signs for everyone today, pulled straight from the real DMV sign test.',
    picture: <MatchCards />,
    cta: "Play today's board",
  },
  {
    href: '/games/reaction-test',
    title: 'Brake Reaction Test',
    description: 'Five rounds. Tap the instant it turns green, and see what your reaction time actually costs you in stopping distance at real driving speeds.',
    picture: <TapTarget />,
    cta: 'Test your reflexes',
  },
];

export default function GamesPage() {
  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      <section className="bg-white border-b border-gray-200">
        <div className="container mx-auto px-4 py-10 md:py-12 max-w-6xl">
          <h1 className="text-4xl md:text-5xl font-extrabold tracking-tight text-gray-900 mb-3">DMV Games</h1>
          <p className="text-lg md:text-xl text-gray-700 max-w-2xl">
            Learn California traffic rules without reading a textbook. Free games, no signup.
          </p>
        </div>
      </section>

      <main className="container mx-auto px-4 py-10 max-w-6xl flex flex-col gap-10">
        {/* Featured: the one game that is not daily */}
        <section className="bg-dmv-950 text-white rounded-3xl p-6 md:p-8 flex flex-col md:flex-row md:items-center gap-7 md:gap-9">
          <Intersection />
          <div className="flex flex-col items-start gap-3.5 min-w-0">
            <span className={`${tag} bg-dmv-100 text-dmv-950`}>10 levels</span>
            <h2 className="text-2xl md:text-3xl font-extrabold tracking-tight">Right-of-Way Puzzle</h2>
            <p className="text-dmv-100 text-[17px] leading-relaxed">
              Tap cars, cyclists, and pedestrians in the legal order they may proceed through 10 escalating intersections. Get it wrong and you&apos;ll see exactly which California rule caused the crash.
            </p>
            <Link href="/intersection" className={btnPrimary}>
              Play the puzzle <ArrowRight className="w-5 h-5 flex-shrink-0" />
            </Link>
          </div>
        </section>

        <section>
          <SectionHeading
            title="Today's daily games"
            sub="Same board for everyone. Come back tomorrow for a new one."
            className="mb-4"
          />
          <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
            {DAILY_GAMES.map((game) => (
              <Link
                key={game.href}
                href={game.href}
                className="group bg-white rounded-3xl border border-gray-200 hover:border-gray-400 transition-colors overflow-hidden flex flex-col"
              >
                <span aria-hidden="true" className="h-44 bg-dmv-100 flex items-center justify-center">
                  {game.picture}
                </span>
                <span className="p-5 md:p-6 flex flex-col gap-2 flex-1">
                  <span className={`${tag} bg-green-100 text-green-900 self-start`}>Daily</span>
                  <h3 className="text-xl font-extrabold text-gray-900">{game.title}</h3>
                  <p className="text-gray-600 text-[15px] leading-relaxed">{game.description}</p>
                  <span className="mt-auto pt-2 font-bold text-dmv-700 group-hover:text-dmv-950 inline-flex items-center gap-1.5">
                    {game.cta} <ArrowRight className="w-4 h-4" />
                  </span>
                </span>
              </Link>
            ))}
          </div>
        </section>

        <CtaBand
          title="Done playing?"
          text="See how you do on a full practice test. Free, no signup."
          href="/practice-test"
          label="Take a practice test"
        />
      </main>

      <Footer />
      <CookieBanner />
    </div>
  );
}
