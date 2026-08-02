"use client";

// "● {n} opportunities live now" hero badge. Renders the SSR-provided initial
// count in first paint; the live client count takes over after hydration.
// Non-numeric fallback while neither is available — no invented numbers.
import { useOpportunities } from "@/lib/hooks/useOpportunities";

export function LivePulseBadge({ initialCount }: { initialCount?: number }) {
  const { data: items = [] } = useOpportunities();
  const count = items.length || initialCount || 0;

  return (
    <span className="nx-pulse-badge reveal">
      <span className="pulse-dot" aria-hidden="true" />
      {count > 0 ? `${count.toLocaleString()} opportunities live now` : "Live · updated daily"}
    </span>
  );
}
