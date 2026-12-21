import Header from '../../components/Header';
import Footer from '../../components/Footer';
import CookieBanner from '../../components/CookieBanner';
import YouTubeCTA from '../../components/YouTubeCTA';
import Link from 'next/link';
import { Play, ArrowRight } from 'lucide-react';
import { SectionHeading, btnPrimary, tag } from '@/components/landing/ui';
import videosData from '../../data/videos.json';

export const metadata = {
  title: 'Videos',
  description: 'Free California DMV videos: practice tests with answers, behind-the-wheel tips, road signs, kiosk renewals and license guides, in English and Spanish.',
};

const OUR_VIDEOS = videosData.ourVideos;

const DMV_VIDEOS = [
  {
    id: 'eQ8AGkmtS1Q',
    title: 'Tips to pass your driving test',
    description: 'The official California DMV guide to what examiners look for and how to avoid the most common test failures.',
  },
  {
    id: 'cYdZZdtdsMw',
    title: 'Traffic signs — rules of the road',
    description: 'Official California DMV lesson on regulatory, warning, and guide signs: shapes, colors, and what they require.',
  },
  {
    id: 'xmNYLKYcdrw',
    title: 'Right of way — rules of the road',
    description: 'Who goes first at intersections, crosswalks, and merges — one of the most tested topics on the written exam.',
  },
  {
    id: 'QHFpGAmgct4',
    title: 'Intersections — rules of the road',
    description: 'How to navigate controlled and uncontrolled intersections, 4-way stops, and left-turn situations safely.',
  },
  {
    id: '04-J4_dfXxU',
    title: 'Speed limits — rules of the road',
    description: 'Every California default speed limit explained: residential streets, school zones, alleys, freeways, and the Basic Speed Law.',
  },
  {
    id: '9HwjrJ7J-oU',
    title: 'Parking — rules of the road',
    description: 'Colored curbs, hill parking, fire hydrant distances, and other parking rules that show up on the written test.',
  },
  {
    id: '7GrrcUR97E8',
    title: 'What to do during a traffic stop',
    description: 'Official Department of Justice and California DMV guidance on how to handle a traffic stop safely and lawfully.',
  },
  {
    id: 'D6mHYKMdPJY',
    title: 'Preparing for the motorcycle driving test',
    description: 'Official California DMV motorcycle test prep: what the examiner watches for and how to ride through each maneuver.',
  },
  {
    id: 'ILbrTbz3uLM',
    title: 'Upgrade to a REAL ID now',
    description: 'What a REAL ID is, why you need it for domestic flights and federal buildings, and what documents to bring to the DMV.',
  },
];

// Each official lesson links to the matching practice on this site.
const PRACTICE_LINKS: { match: RegExp; label: string; href: string }[] = [
  { match: /traffic signs/i, label: 'Road signs test', href: '/california-dmv-road-signs-test' },
  { match: /speed limits/i, label: 'Speed limits test', href: '/california-dmv-speed-limit-test' },
  { match: /parking/i, label: 'Parking test', href: '/california-dmv-parking-test' },
  { match: /right of way|intersections/i, label: 'Right-of-way puzzle', href: '/intersection' },
  { match: /pass your driving test/i, label: 'Driving test score sheet', href: '/driving-performance-evaluation-score-sheet' },
  { match: /real id/i, label: 'REAL ID checklist', href: '/california-real-id-checklist' },
];

type Video = { id: string; title: string; description: string };

function Thumb({ video, large = false }: { video: Video; large?: boolean }) {
  return (
    <div className={`relative aspect-video bg-gray-900 overflow-hidden ${large ? 'rounded-2xl' : 'rounded-xl'}`}>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img
        src={`https://img.youtube.com/vi/${video.id}/hqdefault.jpg`}
        alt=""
        loading={large ? 'eager' : 'lazy'}
        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
      />
      <div className="absolute inset-0 flex items-center justify-center bg-black/20 group-hover:bg-black/30 transition-colors">
        <div className={`${large ? 'w-16 h-16' : 'w-12 h-12'} rounded-full bg-white/90 flex items-center justify-center shadow-lg`}>
          <Play className={`${large ? 'w-7 h-7' : 'w-5 h-5'} text-dmv-950 fill-dmv-950 ml-0.5`} />
        </div>
      </div>
    </div>
  );
}

function VideoCard({ video }: { video: Video }) {
  const practice = PRACTICE_LINKS.find((l) => l.match.test(video.title));
  return (
    <div className="bg-white rounded-2xl border border-gray-200 p-3.5 pb-4 flex flex-col">
      <a
        href={`https://www.youtube.com/watch?v=${video.id}`}
        target="_blank"
        rel="noopener noreferrer"
        className="group block"
      >
        <Thumb video={video} />
        <h3 className="text-base font-bold text-gray-900 mt-3 mb-1 leading-snug group-hover:text-dmv-700 transition-colors">
          {video.title}
        </h3>
      </a>
      <p className="text-sm text-gray-600 leading-relaxed">{video.description}</p>
      {practice && (
        <Link
          href={practice.href}
          className="mt-auto pt-2 inline-flex items-center gap-1.5 min-h-[44px] font-bold text-[15px] text-primary-700 hover:text-primary-800"
        >
          {practice.label} <ArrowRight className="w-4 h-4" />
        </Link>
      )}
    </div>
  );
}

export default function VideosPage() {
  const [featured, ...moreOurs] = OUR_VIDEOS;
  const lessons = DMV_VIDEOS.filter((v) => /rules of the road/i.test(v.title));
  const otherOfficial = DMV_VIDEOS.filter((v) => !/rules of the road/i.test(v.title));

  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      <section className="bg-dmv-950 text-white">
        <div className="container mx-auto px-4 py-10 md:py-12 max-w-6xl">
          <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-5">
            <div>
              <h1 className="text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight mb-3">DMV California videos</h1>
              <p className="text-lg text-dmv-100 max-w-xl">
                Practice test walkthroughs, driving test tips, license guides, and more, all free on our YouTube channel.
              </p>
            </div>
            <YouTubeCTA variant="subscribe" compact source="videos_page_header" />
          </div>
        </div>
      </section>

      <main className="container mx-auto px-4 py-10 max-w-6xl flex flex-col gap-12">

        {/* Featured video with the matching test */}
        {featured && (
          <section className="bg-white rounded-3xl border border-gray-200 p-4 md:p-5 grid grid-cols-1 lg:grid-cols-[1.25fr_1fr] gap-5 lg:gap-8 items-center">
            <a href={`https://www.youtube.com/watch?v=${featured.id}`} target="_blank" rel="noopener noreferrer" className="group block">
              <Thumb video={featured} large />
            </a>
            <div className="flex flex-col items-start gap-3 px-1 pb-2 lg:p-0">
              <span className={`${tag} bg-primary-100 text-primary-800`}>Start here</span>
              <h2 className="text-2xl font-extrabold text-gray-900 leading-tight">{featured.title}</h2>
              <p className="text-gray-600 leading-relaxed">{featured.description}</p>
              <Link href="/practice-test/california-dmv-practice-test-2026" className={btnPrimary}>
                Take a test yourself <ArrowRight className="w-5 h-5 flex-shrink-0" />
              </Link>
            </div>
          </section>
        )}

        {/* Our videos */}
        <section>
          <SectionHeading title="From our channel" className="mb-5" />
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
            {moreOurs.map((video) => (
              <VideoCard key={video.id} video={video} />
            ))}
          </div>
        </section>

        {/* Official CA DMV videos */}
        <section>
          <SectionHeading
            title="Official California DMV videos: written test topics"
            sub="Produced by the California DMV. Watch the lesson, then practice the same topic."
            className="mb-5"
          />
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
            {lessons.map((video) => (
              <VideoCard key={video.id} video={video} />
            ))}
          </div>
        </section>

        <section>
          <SectionHeading
            title="Official California DMV videos: driving test and more"
            sub="Produced by the California DMV and the Department of Justice."
            className="mb-5"
          />
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
            {otherOfficial.map((video) => (
              <VideoCard key={video.id} video={video} />
            ))}
          </div>
        </section>

      </main>

      <CookieBanner />
      <Footer />
    </div>
  );
}
