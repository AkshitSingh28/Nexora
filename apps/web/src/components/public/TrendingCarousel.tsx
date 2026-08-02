"use client";

import Link from "next/link";
import { useOpportunities } from "@/lib/hooks/useOpportunities";
import { OpportunityCard } from "@/components/public/OpportunityCard";

export function TrendingCarousel() {
  const { data: opportunities = [], isLoading } = useOpportunities();
  const items = opportunities.slice(0, 5);

  return (
    <section className="trending">
      <div className="container">
        <div className="section-kicker">WHAT&apos;S HAPPENING</div>
        <div className="section-header">
          <h2>Trending Opportunities</h2>
          <Link href="/register" className="btn btn-view-all">
            View all
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M9 18l6-6-6-6" />
            </svg>
          </Link>
        </div>

        <div className="carousel" id="trending-carousel">
          {isLoading ? (
            <div style={{ textAlign: "center", color: "var(--text-muted)", padding: "40px 0", width: "100%" }}>
              Loading opportunities...
            </div>
          ) : items.length === 0 ? (
            <div style={{ textAlign: "center", color: "var(--text-muted)", padding: "40px 0", width: "100%" }}>
              No trending opportunities available at the moment.
            </div>
          ) : (
            <div className="carousel-track">
              {/* Duplicate the set for the seamless infinite scroll the CSS expects. */}
              {[...items, ...items].map((item, idx) => (
                <OpportunityCard
                  key={`${item.id}-${idx}`}
                  item={item}
                  options={{ hideLogo: true, hideFooter: true, isCarousel: true }}
                />
              ))}
            </div>
          )}
        </div>
      </div>
    </section>
  );
}
