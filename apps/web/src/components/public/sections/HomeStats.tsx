"use client";

// Home stat band: cell 1 is the live opportunity count (SSR initial → live
// client value); the rest are verifiable product facts, not invented scale.
import { useOpportunities } from "@/lib/hooks/useOpportunities";
import { SOURCE_IDS } from "@/lib/sources";
import { StatBand } from "./StatBand";

export function HomeStats({ initialTotal }: { initialTotal?: number }) {
  const { data: items = [] } = useOpportunities();
  const total = items.length || initialTotal || 0;

  return (
    <StatBand
      stats={[
        { value: total, label: "Live opportunities", initial: initialTotal },
        { value: String(SOURCE_IDS.length), label: "Trusted sources" },
        { value: "Daily", label: "Refresh cadence" },
        { value: "Free", label: "For students" },
      ]}
    />
  );
}
