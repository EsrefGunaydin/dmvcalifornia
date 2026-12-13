import BlogList from './BlogList';
import Header from '../../components/Header';
import Footer from '../../components/Footer';
import CookieBanner from '../../components/CookieBanner';

// Import the extracted blog posts
import blogPostsData from '../../data/blog_posts.json';

export const metadata = {
  title: 'Blog',
  description: 'Read our latest articles about California DMV, driving tests, traffic laws, and driving tips.',
};

export default function BlogPage() {
  const posts = blogPostsData.posts;
  const languageCount = new Set(posts.map((p) => (p as { lang?: string }).lang || 'en')).size;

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
