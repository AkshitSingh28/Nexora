"use client";

// 4-cell stat band (replaces LiveStats). Numeric cells count up from the SSR
// initial value; string cells ("Daily", "Free") render as-is. Only claims that
// are live data or verifiable facts belong here.
import { useCountUp } from "@/lib/hooks/useCountUp";

export type StatItem = {
  value: number | string;
  label: string;
  initial?: number;
};

function StatCell({ stat }: { stat: StatItem }) {
  const isNumeric = typeof stat.value === "number";
  const display = useCountUp(isNumeric ? (stat.value as number) : 0, {
    initial: stat.initial,
  });

  return (
    <div className="stat-cell reveal">
      <div className="stat-value">{isNumeric ? display || "—" : stat.value}</div>
      <div className="stat-label">{stat.label}</div>
    </div>
  );
}

export function StatBand({ stats }: { stats: StatItem[] }) {
  return (
    <div className="stats-band nx-stats-band">
      {stats.map((stat) => (
        <StatCell stat={stat} key={stat.label} />
      ))}
    </div>
  );
}
