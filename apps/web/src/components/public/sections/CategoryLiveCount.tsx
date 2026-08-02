"use client";

// Live per-category count line for category page intros:
// "● 97 live hackathons right now, from Devpost".
// Client-side count from the shared opportunities cache; renders a non-numeric
// placeholder pre-hydration so no number is ever invented.
import { useOpportunities, categoryMatches } from "@/lib/hooks/useOpportunities";
import { SOURCE_META, type SourceId } from "@/lib/sources";

type CategoryLiveCountProps = {
  category: string;
  label: string;
  sourceIds?: readonly SourceId[];
};

export function CategoryLiveCount({ category, label, sourceIds }: CategoryLiveCountProps) {
  const { data: items = [], isLoading } = useOpportunities();
  const count = items.filter((i) => categoryMatches(i, category)).length;

  if (isLoading && !count) {
    return (
      <p className="nx-live-line" aria-hidden="true">
        <span className="pulse-dot" /> Live feed loading…
      </p>
    );
  }
  if (!count) return null;

  const names = (sourceIds || [])
    .map((id) => SOURCE_META[id].label)
    .join(", ");

  return (
    <p className="nx-live-line">
      <span className="pulse-dot" />
      <strong>
        {count.toLocaleString()} live {label}
      </strong>
      {names ? <> right now, aggregated from {names}</> : <> right now</>}
    </p>
  );
}
