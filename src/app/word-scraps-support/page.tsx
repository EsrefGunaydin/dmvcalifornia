import Header from '../../components/Header';
import Footer from '../../components/Footer';

export const metadata = {
  title: 'Word Scraps Support',
  description: 'Help with the Word Scraps word puzzle app for iPhone: how to play, purchases, languages and reminders.',
  alternates: { canonical: '/word-scraps-support' },
};

export default function WordScrapsSupportPage() {
  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      <main className="container mx-auto px-4 py-12">
        <div className="max-w-4xl mx-auto bg-white rounded-lg shadow-md p-8">
          <h1 className="text-4xl font-bold text-gray-900 mb-6">Word Scraps support</h1>

          <section className="mb-8">
            <p className="text-gray-700 leading-relaxed">
              Answers to the questions players ask most about Word Scraps, the fridge-door word puzzle for iPhone.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">How do I play?</h2>
            <p className="text-gray-700 leading-relaxed">
              Each sticky note on the fridge has a short clue. Tap the letter magnets to spell its answer. The last
              note has no clue: it is made of the letters nobody used, and the level&apos;s title is your hint. You
              can see the guide again any time in Settings &gt; How to play.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">I&apos;m stuck on a level</h2>
            <p className="text-gray-700 leading-relaxed">
              Tap Hint to place a correct letter for a few coins. If the clock runs out, your letters stay where they
              are: add more time or restart the level.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">I bought coins or Remove Ads but didn&apos;t get them</h2>
            <p className="text-gray-700 leading-relaxed">
              Open the shop and tap Restore purchases. Remove Ads comes back automatically. Purchases are handled by
              Apple, so for a missing coin pack or a refund, use{' '}
              <a href="https://reportaproblem.apple.com" className="text-dmv-700 underline" rel="noopener noreferrer" target="_blank">
                Report a Problem
              </a>{' '}
              on Apple&apos;s site.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Can I play in another language?</h2>
            <p className="text-gray-700 leading-relaxed">
              Yes. Tap the flag on the home screen, or open Settings, and choose English, Español, Français, Deutsch,
              Türkçe, Português, Italiano or Русский. Each language has its own levels. Your coins are shared.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">How do I stop the gift reminders?</h2>
            <p className="text-gray-700 leading-relaxed">
              In the game, open Settings and turn off Gift reminders.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Can I stop personalized ads?</h2>
            <p className="text-gray-700 leading-relaxed">
              Yes. Go to iPhone Settings &gt; Privacy &amp; Security &gt; Tracking and turn tracking off for Word
              Scraps. To remove ads between levels completely, buy Remove Ads in the shop.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Does my progress move to a new iPhone?</h2>
            <p className="text-gray-700 leading-relaxed">
              Progress is stored on your device. Your Game Center scores and Remove Ads purchase follow your Apple
              Account.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Still need help?</h2>
            <p className="text-gray-700 leading-relaxed">
              Leave a review on the Word Scraps App Store page and tell us what happened. We read every one.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Privacy</h2>
            <p className="text-gray-700 leading-relaxed">
              See the{' '}
              <a href="/word-scraps-privacy" className="text-dmv-700 underline">Word Scraps privacy policy</a>.
            </p>
          </section>
        </div>
      </main>

      <Footer />
    </div>
  );
}
