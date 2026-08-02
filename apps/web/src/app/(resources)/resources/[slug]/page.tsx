import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { articles, getArticle } from "@/lib/resources-articles";

export function generateStaticParams() {
  return articles.map((a) => ({ slug: a.slug }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  const { slug } = await params;
  const article = getArticle(slug);
  if (!article) return {};
  return { title: `${article.title} | Nexora`, description: article.lede };
}

// Article header matches resources/*.html (nav without Freelance, single CTA).
function ArticleHeader() {
  return (
    <header className="nx-nav-wrap">
      <div className="nx-nav nx-shell">
        <Link className="nx-brand" href="/">
          <span className="nx-brand-mark" aria-hidden="true">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src="/assets/nexora-logo-light.png" alt="" />
          </span>
          <span>Nexora</span>
        </Link>
        <nav className="nx-links">
          <Link href="/opportunities">Opportunities</Link>
          <Link href="/hackathons">Hackathons</Link>
          <Link href="/internships">Internships</Link>
          <Link href="/resources">Resources</Link>
        </nav>
        <div className="nx-actions">
          <Link className="nx-btn" href="/register">
            Get Started
          </Link>
        </div>
      </div>
    </header>
  );
}

export default async function ResourceArticlePage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const article = getArticle(slug);
  if (!article) notFound();

  return (
    <>
      <ArticleHeader />
      <main className="nx-shell nx-article">
        <p className="nx-kicker">{article.kicker}</p>
        <h1>{article.title}</h1>
        <p className="nx-article-lede">{article.lede}</p>
        {article.sections.map((s) => (
          <section key={s.heading}>
            <h2>{s.heading}</h2>
            {s.body && <p>{s.body}</p>}
            {s.list && (
              <ul>
                {s.list.map((li) => (
                  <li key={li}>{li}</li>
                ))}
              </ul>
            )}
          </section>
        ))}
        <div className="nx-article-links">
          {article.links.map((l) => (
            <Link key={l.href} href={l.href}>
              {l.label}
            </Link>
          ))}
        </div>
      </main>
    </>
  );
}
