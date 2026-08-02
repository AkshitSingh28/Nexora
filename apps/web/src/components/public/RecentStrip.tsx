"use client";

// "Recently added" strip ported from renderRecentStrip() in
// public-opportunities.js. Filters by category, sorts by updatedAt, shows 8.
import { useOpportunities } from "@/lib/hooks/useOpportunities";
import { OpportunityCard } from "@/components/public/OpportunityCard";

export function RecentStrip({
  category = "All",
  heading = "Recently added",
}: {
  category?: string;
  heading?: string;
}) {
  const { data: opportunities = [], isLoading } = useOpportunities();

  let items = opportunities.slice();
  if (category && category !== "All") {
    items = items.filter((o) =>
      (o.tag || o.category || "").toLowerCase().includes(category.toLowerCase()),
    );
  }
  items.sort((a, b) => (b.updatedAt?.seconds || 0) - (a.updatedAt?.seconds || 0));
  items = items.slice(0, 8);

  if (!isLoading && items.length === 0) return null;

  return (
    <section className="container reveal" data-recent-wrap style={{ marginTop: 8 }}>
      <div className="section-kicker">FRESH ON NEXORA</div>
      <h2 style={{ fontSize: 28, marginBottom: 20 }}>{heading}</h2>
      <div id="recent-strip">
        {isLoading ? (
          <div style={{ color: "var(--text-muted)", padding: "20px 0" }}>Loading…</div>
        ) : (
          <div className="recent-track">
            {items.map((item) => (
              <OpportunityCard
                key={item.id}
                item={item}
                options={{ hideFooter: true, className: "recent-card" }}
              />
            ))}
          </div>
        )}
      </div>
    </section>
  );
}
