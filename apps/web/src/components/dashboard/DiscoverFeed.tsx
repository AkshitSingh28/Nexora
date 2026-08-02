"use client";

// Discover feed (ported from discover.html). White .opp-card list via DiscoverCard,
// an in-app detail view (DiscoverDetail), and the advanced-filters drawer
// (mode / eligibility / location / sort).
import { useMemo, useState } from "react";
import { useSearchParams } from "next/navigation";
import { useOpportunities, modeMatches, type OpportunityDoc } from "@/lib/hooks/useOpportunities";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { DiscoverCard } from "@/components/dashboard/DiscoverCard";
import { DiscoverDetail } from "@/components/dashboard/DiscoverDetail";

const CATEGORIES = ["All", "Hackathon", "Internship", "Competition", "Research", "Volunteer", "Freelance"];

export function DiscoverFeed() {
  const { data: opportunities = [], isLoading } = useOpportunities();
  const { saved } = useDashboardData();
  const q = (useSearchParams().get("q") || "").toLowerCase();
  const [category, setCategory] = useState("All");
  const [detail, setDetail] = useState<OpportunityDoc | null>(null);
  const [filtersOpen, setFiltersOpen] = useState(false);
  const [modes, setModes] = useState<string[]>([]);
  const [location, setLocation] = useState("All");
  const [sort, setSort] = useState("Match");
  const savedIds = new Set(saved.map((s) => (s.opportunityId as string) || s.id));

  const toggleMode = (m: string) => setModes((prev) => (prev.includes(m) ? prev.filter((x) => x !== m) : [...prev, m]));

  const filtered = useMemo(() => {
    let list = opportunities.filter((o) => {
      const catMatch = category === "All" || (o.category || o.tag || "").toLowerCase() === category.toLowerCase();
      const modeMatch = modes.length === 0 || modes.some((m) => modeMatches(o, m));
      const locMatch = location === "All" || `${o.location || ""} ${o.mode || ""}`.toLowerCase().includes(location.toLowerCase());
      const qMatch = !q || `${o.title || ""} ${o.tag || o.category || ""} ${o.focus || ""} ${o.subtitle || ""}`.toLowerCase().includes(q);
      return catMatch && modeMatch && locMatch && qMatch;
    });
    if (sort === "Title") list = [...list].sort((a, b) => (a.title || "").localeCompare(b.title || ""));
    return list;
  }, [opportunities, category, modes, location, sort, q]);

  if (detail) {
    return (
      <section className="discover-view-section">
        <DiscoverDetail item={detail} onBack={() => setDetail(null)} />
      </section>
    );
  }

  return (
    <section className="discover-view-section">
      <div className="discover-header-area">
        <div>
          <h1>Discover Opportunities</h1>
          <p style={{ color: "var(--text-body)", fontSize: 14, marginTop: 4 }}>
            Explore verified opportunities matched to your profile and interests.
          </p>
        </div>
      </div>

      <div className="discover-filters-row" style={{ marginTop: 16, display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: 12 }}>
        <div className="category-pills" id="discover-category-tabs">
          {CATEGORIES.map((c) => (
            <button key={c} className={`category-pill${category === c ? " active" : ""}`} data-category={c} onClick={() => setCategory(c)}>
              {c === "All" ? "All" : `${c}s`}
            </button>
          ))}
        </div>
        <button className="btn-filters-trigger" onClick={() => setFiltersOpen(true)}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3" />
          </svg>
          Advanced Filters
        </button>
      </div>

      <div id="discover-feed-status" style={{ margin: "16px 0", fontSize: 14, fontWeight: 500, color: "var(--text-body)" }}>
        {isLoading ? "Loading opportunities…" : `${filtered.length} opportunities`}
      </div>

      <div className="opp-grid" id="discover-feed-grid" style={{ marginTop: 16 }}>
        {isLoading ? (
          <div className="empty-state" style={{ gridColumn: "1/-1" }}>Loading opportunities…</div>
        ) : filtered.length === 0 ? (
          <div className="empty-state" style={{ gridColumn: "1/-1" }}>
            No opportunities match these filters — try clearing them.
          </div>
        ) : (
          filtered.map((item) => <DiscoverCard key={item.id} item={item} saved={savedIds.has(item.id)} onViewDetails={setDetail} />)
        )}
      </div>

      {/* Advanced filters drawer */}
      <div className={`drawer-backdrop${filtersOpen ? " open" : ""}`} style={{ display: filtersOpen ? "block" : "none" }} onClick={() => setFiltersOpen(false)} />
      <aside className={`drawer-container${filtersOpen ? " open" : ""}`} style={{ transform: filtersOpen ? "translateX(0)" : undefined }}>
        <div className="drawer-header">
          <h3>Refine your search</h3>
          <div className="drawer-header-actions">
            <button className="btn-clear-filters" onClick={() => { setModes([]); setLocation("All"); setSort("Match"); }}>Clear All</button>
            <button className="btn-close-drawer" onClick={() => setFiltersOpen(false)} aria-label="Close filters">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" />
              </svg>
            </button>
          </div>
        </div>
        <div className="drawer-content">
          <div>
            <div className="filter-group-title">Mode</div>
            <div className="filter-checkbox-list">
              {["Online", "In-person", "Hybrid", "Remote"].map((m) => (
                <label className="filter-checkbox-item" key={m}>
                  <input type="checkbox" checked={modes.includes(m)} onChange={() => toggleMode(m)} /> {m}
                </label>
              ))}
            </div>
          </div>
          <div>
            <div className="filter-group-title">Location</div>
            <select value={location} onChange={(e) => setLocation(e.target.value)} style={{ width: "100%", padding: 10, border: "1px solid var(--border-color)", borderRadius: 8, fontSize: 13 }}>
              <option value="All">All Locations</option>
              <option value="India">India</option>
              <option value="Remote">Remote Only</option>
              <option value="Global">Global</option>
            </select>
          </div>
          <div>
            <div className="filter-group-title">Sort By</div>
            <select value={sort} onChange={(e) => setSort(e.target.value)} style={{ width: "100%", padding: 10, border: "1px solid var(--border-color)", borderRadius: 8, fontSize: 13 }}>
              <option value="Match">Most Relevant (Match %)</option>
              <option value="Title">Alphabetical (A-Z)</option>
            </select>
          </div>
        </div>
      </aside>
    </section>
  );
}
