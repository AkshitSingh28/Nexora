"use client";

// Real product slice: a compact list of live opportunities (favicon, title,
// source badge, deadline, reward). Used inside StepSpine, category intros, and
// audience pages so "the product" shown on marketing pages is always real data.
import Link from "next/link";
import {
  useOpportunities,
  websiteLogoUrl,
  formatDeadline,
  getListedReward,
  initials,
  type OpportunityDoc,
} from "@/lib/hooks/useOpportunities";
import { SourceBadge } from "@/components/public/SourceBadge";

type FeedPreviewProps = {
  category?: string;
  /** Pin the preview to a single sourcing platform (e.g. "devpost"). */
  source?: string;
  limit?: number;
  variant?: "rows" | "cards";
};

function matchesCategory(item: OpportunityDoc, category?: string): boolean {
  if (!category) return true;
  const tag = String(item.tag || item.category || "").toLowerCase();
  return tag.includes(category.toLowerCase());
}

function RowLogo({ item }: { item: OpportunityDoc }) {
  const src =
    item.logo && /^(https?:|assets\/)/.test(item.logo)
      ? item.logo
      : websiteLogoUrl(item.website || item.officialUrl);
  if (src) {
    // eslint-disable-next-line @next/next/no-img-element -- external favicons/logos
    return <img className="nx-feed-logo" src={src} alt="" width={28} height={28} loading="lazy" />;
  }
  return <span className="nx-feed-logo nx-feed-logo--fallback">{initials(item.title)}</span>;
}

export function FeedPreview({ category, source, limit = 3, variant = "rows" }: FeedPreviewProps) {
  const { data: items = [], isLoading } = useOpportunities();
  // Freshest first (mirrors RecentStrip). When pinned to one source, show that
  // source only; otherwise prefer source diversity so the slice visually proves
  // "one feed, every platform" instead of one batch.
  const fresh = items
    .filter((i) => matchesCategory(i, category))
    .filter((i) => !source || i.source === source)
    .sort((a, b) => (b.updatedAt?.seconds || 0) - (a.updatedAt?.seconds || 0));
  let filtered: typeof fresh;
  if (source) {
    filtered = fresh.slice(0, limit);
  } else {
    const seen = new Set<string>();
    const diverse: typeof fresh = [];
    for (const item of fresh) {
      const key = item.source || "manual";
      if (!seen.has(key)) {
        seen.add(key);
        diverse.push(item);
        if (diverse.length === limit) break;
      }
    }
    for (const item of fresh) {
      if (diverse.length === limit) break;
      if (!diverse.includes(item)) diverse.push(item);
    }
    filtered = diverse;
  }

  if (isLoading && !filtered.length) {
    return (
      <div className={`nx-feed nx-feed--${variant}`} aria-hidden="true">
        {Array.from({ length: limit }).map((_, i) => (
          <div className="nx-feed-row nx-feed-row--skeleton" key={i} />
        ))}
      </div>
    );
  }

  if (!filtered.length) return null;

  return (
    <div className={`nx-feed nx-feed--${variant}`}>
      {filtered.map((item) => (
        <div className="nx-feed-row" key={item.id}>
          <RowLogo item={item} />
          <div className="nx-feed-main">
            <div className="nx-feed-title">{item.title || "Untitled opportunity"}</div>
            <div className="nx-feed-meta">
              <span>{formatDeadline(item.deadline)}</span>
              <span className="nx-feed-dot" aria-hidden="true">·</span>
              <span>{getListedReward(item).value}</span>
            </div>
          </div>
          <SourceBadge source={item.source} />
        </div>
      ))}
      <Link href="/opportunities" className="nx-feed-more">
        Browse all opportunities →
      </Link>
    </div>
  );
}
