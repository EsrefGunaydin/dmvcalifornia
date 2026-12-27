import Link from 'next/link';
import Header from '../../components/Header';
import Footer from '../../components/Footer';

export const metadata = {
  title: 'Privacy Policy',
  description:
    'What DMVCalifornia.us and its iPhone app collect, how ads and cookies work, and how to change your choices or have your information deleted.',
};

// Change this by hand whenever the text below changes.
const LAST_UPDATED = 'December 27, 2026';

const heading = 'text-2xl font-bold text-gray-900 mb-4';
const text = 'text-gray-700 leading-relaxed mb-4';
const textAfterList = 'text-gray-700 leading-relaxed mt-4';
const list = 'list-disc list-outside text-gray-700 leading-relaxed space-y-2 pl-6';
const link = 'text-dmv-700 underline';

export default function PrivacyPolicyPage() {
  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      {/* Content */}
      <main className="container mx-auto px-4 py-12">
        <div className="max-w-4xl mx-auto bg-white rounded-lg shadow-md p-8">
          <h1 className="text-4xl font-bold text-gray-900 mb-6">Privacy policy</h1>

          <p className="text-gray-600 mb-8">
            <strong>Last updated:</strong> {LAST_UPDATED}
          </p>

          <section className="mb-8">
            <h2 className={heading}>Who we are</h2>
            <p className={text}>This policy covers the DMVCalifornia.us website and the DMV Practice Tests: CA Exam app for iPhone and iPad. Both are privately owned. <strong>We are not affiliated with the California Department of Motor Vehicles (DMV) or any other government agency.</strong></p>
            <p className={text}>Our other apps have their own privacy policies.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Information you give us</h2>
            <p className={text}>You do not need an account to use the website or the app. We receive personal information from you only when you choose to send it:</p>
            <ul className={list}>
              <li><strong>Leaderboards:</strong> the name you enter, your score, the test or game, and the date. These are public. You can use a nickname.</li>
              <li><strong>Email address:</strong> optional when you submit a score. It is stored with your score but never shown on the leaderboard. If the box for study tips and practice reminders is ticked when you submit, we may email you. You can untick it first, and every email has an unsubscribe link.</li>
              <li><strong>Browser notifications:</strong> if you turn on reminders on the website, we store the technical address your browser gives us to deliver them.</li>
            </ul>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Information collected automatically</h2>
            <p className={text}>When you use the website, Google Analytics, Google AdSense and our hosting provider collect:</p>
            <ul className={list}>
              <li>the pages you visit, the site that sent you here, and the time of your visit</li>
              <li>actions such as finishing a test and the result, or tapping a link to our app</li>
              <li>your browser, device type and operating system</li>
              <li>your IP address, which also shows your approximate location</li>
              <li>cookies and similar identifiers</li>
            </ul>
            <p className={textAfterList}>Your test progress, past results and game scores on the website are saved in your own browser. Clearing your browser data removes them.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Cookies and advertising on the website</h2>
            <p className={text}>The website is free and is paid for by ads. We use Google AdSense to show them.</p>
            <ul className={list}>
              <li>Third-party vendors, including Google, use cookies to show ads based on your earlier visits to this website or other websites.</li>
              <li>Google&apos;s advertising cookies let Google and its partners show you ads based on your visits to this and other sites.</li>
              <li>We use Google Analytics cookies to count visits and see how the website is used.</li>
            </ul>
            <p className={textAfterList}>You can turn off personalized ads in <a href="https://myadcenter.google.com/" className={link} target="_blank" rel="noopener noreferrer">Google My Ad Center</a> and opt out of many other companies at <a href="https://optout.aboutads.info/" className={link} target="_blank" rel="noopener noreferrer">aboutads.info</a>. You will still see ads, but they will not be based on your activity. Google explains more in <a href="https://policies.google.com/technologies/partner-sites" className={link} target="_blank" rel="noopener noreferrer">How Google uses information from sites or apps that use its services</a>.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>The iPhone and iPad app</h2>
            <p className={text}>Your test history, bookmarks, streak, test date and reminder settings stay on your device. So do your answers to the setup questions: your study language, your license type and whether you are under 18. We do not receive them, and deleting the app removes them. Study reminders are created on your device, and we do not receive them. If you submit a score to the leaderboard, it is sent to us as described above.</p>
            <p className={text}>The app shows ads from Google AdMob. To show and measure them, Google may collect:</p>
            <ul className={list}>
              <li>your device&apos;s advertising identifier, only if you allow tracking when the app asks</li>
              <li>your approximate location, estimated from your IP address</li>
              <li>which ads were shown and tapped, plus basic app activity, crash and performance data</li>
            </ul>
            <p className={textAfterList}>If you choose &quot;Ask App Not to Track&quot;, the app works the same and still shows ads, without your advertising identifier. You can change this in iOS Settings, under Privacy &amp; Security, then Tracking. If you tell the app that you are under 18, it does not ask to track you, and it asks Google for ads that are not personalized. The blog inside the app is our website, so the website sections of this policy apply there.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Who receives information</h2>
            <p className={text}>We do not sell your name, email address or scores. We use these companies to run the website and the app:</p>
            <ul className={list}>
              <li>Google, for ads, analytics and YouTube videos</li>
              <li>Vercel, which hosts the website</li>
              <li>MongoDB, which stores leaderboard entries, email addresses and notification sign-ups</li>
              <li>Resend, which sends our emails</li>
              <li>the notification service run by your browser maker, if you turn on reminders</li>
            </ul>
            <p className={textAfterList}>Some links to driving schools and other services are affiliate links. If you follow one, that company or its affiliate network can see that you came from our website, and we may earn a commission. We may also disclose information when the law requires it or to protect our rights or the rights of others.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Your choices and rights</h2>
            <ul className={list}>
              <li>Turn off personalized ads, or change tracking in iOS Settings, as described above.</li>
              <li>Block or delete cookies in your browser settings.</li>
              <li>Unsubscribe from emails with the link at the bottom of any email.</li>
              <li>Turn off notifications in your browser or phone settings.</li>
              <li>Ask us what information we hold about you, or ask us to correct or delete it, including a leaderboard entry. Contact details are at the end of this policy.</li>
            </ul>
          </section>

          <section className="mb-8">
            <h2 className={heading}>California residents</h2>
            <p className={text}>California law gives residents rights over their personal information, including the right to know what is collected, to have it corrected or deleted, and to opt out of its sale or sharing. We do not sell personal information for money. Allowing Google to use cookies or an advertising identifier for personalized ads may count as &quot;sharing&quot; under California law. You can opt out using the ad choices above. We will not treat you differently for using these rights.</p>
            <p className={text}>Our website does not currently respond to Do Not Track or Global Privacy Control signals from your browser. Other companies, such as Google, may collect information about your activity over time and across different websites when you use ours.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Visitors from Europe, the UK and Switzerland</h2>
            <p className={text}>Where the law requires consent for cookies or personalized ads, you may see a consent message from Google. If the app shows you that message, you can change your answer later on its About screen, under Ad privacy choices.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Children and teens</h2>
            <p className={text}>The website and app are for people preparing for a California driver license or permit. They are not directed at children under 13, and we do not knowingly collect personal information from them. If you believe a child under 13 has sent us information, contact us and we will delete it.</p>
            <p className={text}>If you are under 18, we suggest using a nickname on the leaderboard and leaving the email field empty.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>How long we keep information</h2>
            <p className={text}>We keep leaderboard entries and the email addresses sent with them until you ask us to delete them. If you unsubscribe, we stop emailing you, but the address stays with your score until you ask us to remove it. Google keeps analytics and advertising data under its own policies.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Links to other websites</h2>
            <p className={text}>We link to other websites, including DMV.ca.gov. Their own privacy policies apply when you visit them.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Changes to this policy</h2>
            <p className={text}>When we change this policy, we post the new version here and update the date at the top.</p>
          </section>

          <section className="mb-8">
            <h2 className={heading}>Contact us</h2>
            <p className={text}>For privacy questions or requests, email <a href="mailto:info@dmvcalifornia.us" className={link}>info@dmvcalifornia.us</a>.</p>
          </section>

          <div className="mt-12 pt-8 border-t border-gray-200">
            <Link
              href="/blog"
              className="inline-flex items-center text-primary hover:text-primary-600 font-semibold transition-colors"
            >
              <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 19l-7-7m0 0l7-7m-7 7h18" />
              </svg>
              Back to Blog
            </Link>
          </div>
        </div>
      </main>

      <Footer />
    </div>
  );
}
