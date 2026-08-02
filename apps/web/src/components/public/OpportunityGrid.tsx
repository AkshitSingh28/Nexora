"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useMemo, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { useOpportunities, modeMatches, type OpportunityDoc } from "@/lib/hooks/useOpportunities";
import { OpportunityCard } from "@/components/public/OpportunityCard";

const LOCK_AFTER = 6;
const LOCK_PREVIEW = 6;

type Pill = { label: string; category: string };

const DEFAULT_PILLS: Pill[] = [
  { label: "All", category: "All" },
  { label: "Hackathons", category: "Hackathon" },
  { label: "Internships", category: "Internship" },
  { label: "Projects", category: "Project" },
  { label: "Scholarships", category: "Scholarship" },
];

const MODE_PILLS = ["All", "Online", "In-person", "Hybrid"];

export function OpportunityGrid({
  defaultCategory = "All",
  categoryLabel = "opportunities",
  showCategoryPills = true,
  showModePills = false,
  pills = DEFAULT_PILLS,
}: {
  defaultCategory?: string;
  categoryLabel?: string;
  showCategoryPills?: boolean;
  showModePills?: boolean;
  pills?: Pill[];
}) {
  const { user } = useAuth();
  const isAuthed = Boolean(user);
  const { data: opportunities = [], isLoading } = useOpportunities();
  const searchParams = useSearchParams();
  const urlCategory = searchParams.get("category");
  const urlSearch = searchParams.get("search") || "";

  const [activeCategory, setActiveCategory] = useState(urlCategory || defaultCategory);
  const [activeMode, setActiveMode] = useState("All");
  const [searchText, setSearchText] = useState(urlSearch);

  const filtered = useMemo(() => {
    const needle = searchText.toLowerCase();
    return opportunities.filter((item) => {
      const tag = (item.tag || item.category || "").toLowerCase();
      const title = (item.title || "").toLowerCase();
      const focus = (item.focus || "").toLowerCase();
      const subtitle = (item.subtitle || "").toLowerCase();
      const matchesCategory =
        activeCategory === "All" || tag.includes(activeCategory.toLowerCase());
      const matchesSearch =
        !needle || title.includes(needle) || focus.includes(needle) || subtitle.includes(needle);
      return matchesCategory && matchesSearch && modeMatches(item, activeMode);
    });
  }, [opportunities, activeCategory, activeMode, searchText]);

  return (
    <>
      <div className="search-container" style={{ margin: "0 auto 32px", maxWidth: 600 }}>
        <input
          type="text"
          id="opp-search-input"
          className="search-input"
          placeholder="Search opportunities..."
          value={searchText}
          onChange={(e) => setSearchText(e.target.value)}
        />
      </div>

      {showCategoryPills && (
        <div className="categories category-pills" style={{ marginBottom: 48, marginTop: 0 }}>
          {pills.map((p) => (
            <button
              key={p.category}
              className={`cat-pill${activeCategory === p.category ? " active" : ""}`}
              onClick={() => setActiveCategory(p.category)}
            >
              {p.label}
            </button>
          ))}
        </div>
      )}

      {showModePills && (
        <div className="categories mode-pills" style={{ marginBottom: 48, marginTop: 0 }}>
          {MODE_PILLS.map((m) => (
            <button
              key={m}
              className={`cat-pill mode-pill${activeMode === m ? " active" : ""}`}
              onClick={() => setActiveMode(m)}
            >
              {m}
            </button>
          ))}
        </div>
      )}

      <div className="trending-grid" id="opportunities-grid">
        {isLoading ? (
          <div style={{ textAlign: "center", color: "var(--text-muted)", padding: "60px 0", width: "100%", gridColumn: "1/-1" }}>
            Loading opportunities...
          </div>
        ) : filtered.length === 0 ? (
          <div className="cat-empty">
            <div className="cat-empty-title">We&apos;re curating {categoryLabel} right now</div>
            <div className="cat-empty-sub">
              New listings land here as our team verifies them. In the meantime, browse every live
              opportunity on Nexora.
            </div>
            <Link
              href="/opportunities"
              className="btn btn-signup"
              style={{ height: 48, padding: "0 28px", borderRadius: "var(--radius-pill)" }}
            >
              Explore all opportunities
            </Link>
          </div>
        ) : filtered.length > LOCK_AFTER ? (
          // Soft-lock is ALWAYS on for the public pages — the full, saveable feed
          // lives in the dashboard. Logged-out users are pushed to register/login;
          // logged-in users are pushed into their dashboard feed (see LockedStack).
          <>
            {filtered.slice(0, LOCK_AFTER).map((item) => (
              <OpportunityCard key={item.id} item={item} />
            ))}
            <LockedStack
              isAuthed={isAuthed}
              hiddenCount={filtered.length - LOCK_AFTER}
              lockedItems={filtered.slice(LOCK_AFTER, LOCK_AFTER + LOCK_PREVIEW)}
            />
          </>
        ) : (
          filtered.map((item) => <OpportunityCard key={item.id} item={item} />)
        )}
      </div>
    </>
  );
}

function LockedStack({
  isAuthed,
  hiddenCount,
  lockedItems,
}: {
  isAuthed: boolean;
  hiddenCount: number;
  lockedItems: OpportunityDoc[];
}) {
  const remaining = hiddenCount > 0 ? hiddenCount : lockedItems.length;
  return (
    <div className="locked-stack">
      <div className="locked-grid">
        {lockedItems.map((item) => (
          <OpportunityCard key={item.id} item={item} options={{ inert: true }} />
        ))}
      </div>
      <div className="lock-overlay">
        <span className="lock-badge">
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
            <path d="M7 11V7a5 5 0 0 1 10 0v4" />
          </svg>
          {isAuthed ? "In your dashboard" : "Members only"}
        </span>
        <div className="lock-title">
          {isAuthed
            ? `Browse ${remaining.toLocaleString()}+ more in your dashboard`
            : `Unlock ${remaining.toLocaleString()}+ more opportunities`}
        </div>
        <div className="lock-sub">
          {isAuthed
            ? "The full, searchable feed lives in your dashboard — with filters and one-tap save to your tracker."
            : "Create a free Nexora account to browse every curated hackathon, internship, and project — and save the ones you like."}
        </div>
        <div className="lock-actions">
          {isAuthed ? (
            <Link
              href="/discover"
              className="btn btn-signup"
              style={{ height: 48, padding: "0 28px", borderRadius: "var(--radius-pill)" }}
            >
              Open dashboard feed
            </Link>
          ) : (
            <>
              <Link
                href="/register"
                className="btn btn-signup"
                style={{ height: 48, padding: "0 28px", borderRadius: "var(--radius-pill)" }}
              >
                Create free account
              </Link>
              <Link href="/login?next=opportunities" className="btn btn-login" style={{ height: 48, padding: "0 28px" }}>
                Log in
              </Link>
            </>
          )}
        </div>
      </div>
    </div>
  );
}
