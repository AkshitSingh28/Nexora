import { Suspense } from "react";
import { OpportunityGrid } from "@/components/public/OpportunityGrid";
import { RecentStrip } from "@/components/public/RecentStrip";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import { CategoryLiveCount } from "@/components/public/sections/CategoryLiveCount";
import { CtaBand } from "@/components/public/sections/CtaBand";
import type { SourceId } from "@/lib/sources";

export type EditorialCard = { kicker: string; heading: string; body: string };

// Shared template for category landing pages (hackathons, internships, etc.).
// Provenance-led: the intro carries a live per-category count, editorial cards
// are category-specific (written per page), and the source band is filtered to
// the platforms that actually feed this category. "browse" renders the live
// filterable grid + soft lock; "cta" renders an honest curating-now panel.
export function CategoryListing({
  title,
  subtitle,
  cards,
  category,
  categoryLabel,
  variant,
  sourceIds,
  recentHeading = "Recently added",
  browseHeading,
  browseSubtitle,
}: {
  title: string;
  subtitle: string;
  cards: EditorialCard[];
  category: string;
  categoryLabel: string;
  variant: "browse" | "cta";
  sourceIds?: readonly SourceId[];
  recentHeading?: string;
  browseHeading?: string;
  browseSubtitle?: string;
}) {
  return (
    <>
      <main>
        <section className="container section">
          <div className="page-intro">
            <h1>{title}</h1>
            <p>{subtitle}</p>
            <CategoryLiveCount category={category} label={categoryLabel} sourceIds={sourceIds} />
          </div>
          <div className="public-grid">
            {cards.map((c) => (
              <article className="public-card reveal" key={c.kicker}>
                <div className="card-kicker">{c.kicker}</div>
                <h2>{c.heading}</h2>
                <p>{c.body}</p>
              </article>
            ))}
          </div>
        </section>
      </main>

      <RecentStrip category={category} heading={recentHeading} />

      {variant === "browse" ? (
        <section className="container section reveal">
          <h2 style={{ fontSize: "var(--fs-h2)", marginBottom: 8 }}>{browseHeading}</h2>
          <p style={{ color: "var(--text-muted)", marginBottom: 24 }}>{browseSubtitle}</p>
          <Suspense fallback={null}>
            <OpportunityGrid
              defaultCategory={category}
              categoryLabel={categoryLabel}
              showCategoryPills={false}
              showModePills
            />
          </Suspense>
        </section>
      ) : (
        <CtaBand
          heading={`We're curating ${categoryLabel} right now`}
          sub="New listings land here as the pipeline verifies them. In the meantime, the full live feed is open."
          primaryHref="/opportunities"
          primaryLabel="Explore all opportunities"
        />
      )}

      <section className="container" style={{ paddingBottom: "var(--section-y)" }}>
        <SourceMarquee sourceIds={sourceIds} />
      </section>
    </>
  );
}
