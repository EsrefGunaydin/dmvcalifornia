import BlogList from './BlogList';
import Header from '../../components/Header';
import Footer from '../../components/Footer';
import CookieBanner from '../../components/CookieBanner';

// Import the extracted blog posts
import blogPostsData from '../../data/blog_posts.json';

export const metadata = {
  title: 'California DMV blog: licenses, tests and rules',
  description: 'Plain guides to the California DMV: getting or renewing a license, REAL ID, passing the written and driving tests, registration, tickets and new laws.',
};

// First <img> in the body, for older posts that have no hero_image
function firstImage(html: string): string | null {
  return html.match(/<img[^>]+src="([^">]+)"/)?.[1] ?? null;
}

export default function BlogPage() {
  // Only what the cards need. Passing whole posts put every article's full
  // text into this page (3 MB of HTML).
  const posts = blogPostsData.posts.map((p) => {
    const post = p as typeof p & { lang?: string; hero_image?: string | null; updatedAt?: string; views?: number };
    return {
      id: post.id,
      title: post.title,
      slug: post.slug,
      excerpt: post.excerpt,
      publishedAt: post.publishedAt,
      updatedAt: post.updatedAt,
      author: post.author,
      tags: post.tags,
      lang: post.lang,
      views: post.views,
      image: post.hero_image || firstImage(post.content),
    };
  });
  const languageCount = new Set(posts.map((p) => p.lang || 'en')).size;

  return (
    <div className="min-h-screen bg-gray-50">
      <Header />

      {/* Hero */}
      <section className="bg-dmv-950 text-white">
        <div className="container mx-auto px-4 py-10 md:py-12">
          <div className="max-w-6xl mx-auto">
            <h1 className="text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight mb-3">
              DMV California Blog
            </h1>
            <p className="text-lg md:text-xl text-dmv-100 max-w-2xl">
              Guides, tips, and advice for California drivers: DMV procedures, driving tests, and traffic laws.
            </p>
            <p className="mt-4 text-sm font-semibold text-dmv-200">
              {posts.length} articles in {languageCount} languages
            </p>
          </div>
        </div>
      </section>

      {/* Blog List with Filters */}
      <BlogList posts={posts} />

      <Footer />
      <CookieBanner />
    </div>
  );
}
