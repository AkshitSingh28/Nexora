import type { ReactNode } from "react";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import type { EditorialCard } from "@/components/public/CategoryListing";

// Static editorial content page (page-intro + public-grid of cards + optional
// extra sections + source band). Used by projects, and other content pages
// that follow the same intro/cards shape.
export function EditorialPage({
  title,
  subtitle,
  cards,
  children,
  showSources = true,
}: {
  title: string;
  subtitle: string;
  cards?: EditorialCard[];
  children?: ReactNode;
  showSources?: boolean;
}) {
  return (
    <>
      <main>
        <section className="container section reveal">
          <div className="page-intro">
            <h1>{title}</h1>
            <p>{subtitle}</p>
          </div>
          {cards && cards.length > 0 && (
            <div className="public-grid">
              {cards.map((c) => (
                <article className="public-card" key={c.kicker}>
                  <div className="card-kicker">{c.kicker}</div>
                  <h2>{c.heading}</h2>
                  <p>{c.body}</p>
                </article>
              ))}
            </div>
          )}
          {children}
        </section>
      </main>
      {showSources && (
        <section className="container" style={{ paddingBottom: "var(--section-y)" }}>
          <SourceMarquee />
        </section>
      )}
    </>
  );
}
