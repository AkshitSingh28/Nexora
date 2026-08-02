// Canonical tracker status taxonomy — ported verbatim from v2-dashboard.js so the
// Home cards and the Track page always agree. Any legacy/free-text status maps
// onto exactly one of these stages.
export const TRACK_STAGES = [
  "Saved",
  "Applied",
  "Submitted",
  "Interview",
  "Offer",
  "Rejected",
  "Completed",
] as const;

export type TrackStage = (typeof TRACK_STAGES)[number];

function clean(value: unknown, fallback = ""): string {
  const s = value == null ? "" : String(value).trim();
  return s || fallback;
}

export function normalizeStage(raw: unknown): TrackStage {
  const s = clean(raw).toLowerCase();
  if (s.includes("complete") || s.includes("won") || s.includes("accept") || s.includes("hired")) return "Completed";
  if (s.includes("reject") || s.includes("declin")) return "Rejected";
  if (s.includes("offer")) return "Offer";
  if (s.includes("interview") || s.includes("screen") || s.includes("shortlist")) return "Interview";
  if (s.includes("submit")) return "Submitted";
  if (s.includes("appl") || s.includes("pending") || s.includes("review")) return "Applied";
  return "Saved";
}

export type TrackerCounts = Record<TrackStage, number>;

export function computeTrackerCounts(
  savedCount: number,
  applications: { status?: string }[],
): TrackerCounts {
  const counts: TrackerCounts = {
    Saved: 0,
    Applied: 0,
    Submitted: 0,
    Interview: 0,
    Offer: 0,
    Rejected: 0,
    Completed: 0,
  };
  counts.Saved += savedCount;
  applications.forEach((a) => {
    counts[normalizeStage(a.status)]++;
  });
  return counts;
}
