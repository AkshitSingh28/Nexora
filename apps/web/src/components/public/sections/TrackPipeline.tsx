// Real tracker taxonomy rendered as pipeline pills — imports the canonical
// TRACK_STAGES the dashboard actually uses (plain const, no firebase baggage).
// Shown inside the how-it-works spine so the "Track" step is the real product.
import { TRACK_STAGES } from "@/lib/dashboard/tracker";

const STAGE_ICONS: Record<string, string> = {
  Saved: "M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z",
  Applied: "M22 2L11 13M22 2l-7 20-4-9-9-4 20-7z",
  Submitted: "M5 13l4 4L19 7",
  Interview: "M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2M8.5 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z",
  Offer: "M6 9H4.5a2.5 2.5 0 0 1 0-5H6m12 5h1.5a2.5 2.5 0 0 0 0-5H18M4 22h16M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22m10-7.34V17c0 .55.47.98.97 1.21C19.15 18.75 20 20.24 20 22M8 2h8v7a4 4 0 0 1-8 0V2z",
  Rejected: "M18 6L6 18M6 6l12 12",
  Completed: "M22 11.08V12a10 10 0 1 1-5.93-9.14M22 4L12 14.01l-3-3",
};

export function TrackPipeline({ active = "Interview" }: { active?: string }) {
  return (
    <div className="nx-pipeline">
      {TRACK_STAGES.map((stage) => (
        <span
          className={`nx-pipeline-pill${stage === active ? " is-active" : ""}`}
          key={stage}
        >
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
            <path d={STAGE_ICONS[stage] || STAGE_ICONS.Saved} />
          </svg>
          {stage}
        </span>
      ))}
    </div>
  );
}
