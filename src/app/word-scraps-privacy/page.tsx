import Header from '../../components/Header';
import Footer from '../../components/Footer';

export const metadata = {
  title: 'Word Scraps Privacy Policy',
  description: 'What the Word Scraps word puzzle app for iPhone collects, why, and who it is shared with.',
  alternates: { canonical: '/word-scraps-privacy' },
};

export default function WordScrapsPrivacyPage() {
  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      <main className="container mx-auto px-4 py-12">
        <div className="max-w-4xl mx-auto bg-white rounded-lg shadow-md p-8">
          <h1 className="text-4xl font-bold text-gray-900 mb-6">Word Scraps privacy policy</h1>

          <p className="text-gray-600 mb-8">
            <strong>Last updated:</strong> November 30, 2026
          </p>

          <section className="mb-8">
            <p className="text-gray-700 leading-relaxed">
              This policy explains what data the Word Scraps app for iPhone collects, why, and who it is shared
              with. The app is published by Esref Gunaydin. This policy covers the app only. The rest of
              DMVCalifornia.us has its own{' '}
              <a href="/privacy-policy" className="text-dmv-700 underline">privacy policy</a>.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">No accounts</h2>
            <p className="text-gray-700 leading-relaxed">
              You don&apos;t need an account to play, and the app never asks for your name, email address, phone
              number or contacts. Your progress, stars, coins, settings and chosen language are stored on your
              device. We don&apos;t receive them.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Advertising</h2>
            <p className="text-gray-700 leading-relaxed mb-4">
              The app is free and shows ads from Google AdMob between levels, plus optional videos you can watch for
              extra coins. To show ads, measure them and prevent fraud, Google may collect:
            </p>
            <ul className="list-disc list-inside text-gray-700 space-y-2 ml-4">
              <li>your device&apos;s advertising identifier, only if you allow tracking</li>
              <li>your approximate location, estimated from your IP address</li>
              <li>which ads were shown and tapped, plus basic app interaction data</li>
            </ul>
            <p className="text-gray-700 leading-relaxed mt-4">
              The first time you open the app, iOS asks whether the app may track you. If you say no, Google
              doesn&apos;t get your advertising identifier and ads are not personalized. You can change this any time
              in iPhone Settings &gt; Privacy &amp; Security &gt; Tracking.
            </p>
            <p className="text-gray-700 leading-relaxed mt-4">
              Where the law requires it, for example in the EU, the UK and Switzerland, the app first asks for your
              consent with Google&apos;s consent form before any personalized ads are shown. Ads in the app are
              limited to content rated PG or lower.
            </p>
            <p className="text-gray-700 leading-relaxed mt-4">
              Google explains how it uses ad data in{' '}
              <a href="https://policies.google.com/technologies/partner-sites" className="text-dmv-700 underline" rel="noopener noreferrer" target="_blank">
                How Google uses information from sites or apps that use its services
              </a>
              {' '}and in{' '}
              <a href="https://policies.google.com/privacy" className="text-dmv-700 underline" rel="noopener noreferrer" target="_blank">
                Google&apos;s privacy policy
              </a>.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Diagnostics</h2>
            <p className="text-gray-700 leading-relaxed">
              Google&apos;s SDKs may collect crash and performance data to keep the app and its ads working. The app
              has no analytics of its own.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">In-app purchases</h2>
            <p className="text-gray-700 leading-relaxed">
              Coin packs and Remove Ads are sold through Apple. Apple handles the payment, and we never see your
              card or Apple Account details. The app only receives Apple&apos;s confirmation that a purchase went
              through, so it can give you what you bought.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Game Center</h2>
            <p className="text-gray-700 leading-relaxed">
              If you sign in to Game Center, your star totals are sent to Apple for the weekly and all-time
              leaderboards, where other players can see them next to your Game Center nickname. Apple handles this
              data under{' '}
              <a href="https://www.apple.com/legal/privacy/" className="text-dmv-700 underline" rel="noopener noreferrer" target="_blank">
                Apple&apos;s privacy policy
              </a>
              . We never see your Apple Account.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Notifications</h2>
            <p className="text-gray-700 leading-relaxed">
              If you allow notifications, the app schedules a reminder on your iPhone when your daily gift is ready.
              The reminder is created on your device and nothing is sent to us. You can turn it off with Gift
              reminders in the app&apos;s settings, or in iPhone Settings.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">What we don&apos;t do</h2>
            <ul className="list-disc list-inside text-gray-700 space-y-2 ml-4">
              <li>We don&apos;t sell your data.</li>
              <li>We don&apos;t collect precise location, contacts, photos or health data.</li>
              <li>
                We don&apos;t knowingly collect data from children under 13. Word Scraps is rated 4+ and is a family
                game, but it is not made specifically for children.
              </li>
            </ul>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Deleting your data</h2>
            <p className="text-gray-700 leading-relaxed">
              Deleting the app removes everything stored on your device. Game Center scores can be managed in your
              Apple Account settings. For anything else, see the{' '}
              <a href="/word-scraps-support" className="text-dmv-700 underline">Word Scraps support page</a>.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Changes to this policy</h2>
            <p className="text-gray-700 leading-relaxed">
              If this policy changes, we&apos;ll update the date at the top of this page.
            </p>
          </section>
        </div>
      </main>

      <Footer />
    </div>
  );
}
