// Server-side public stats for first-paint HTML (hero count, per-source counts).
// Uses Firestore COUNT aggregations via the Admin SDK — 8 cheap queries, no doc
// reads. Returns null when admin credentials are unavailable (e.g. local dev
// without ADC); callers must fall back to non-numeric copy and let the client
// hook fill real numbers after hydration. Never hardcode counts in copy.
import { getAdminDb } from "@/lib/firebase/admin";
import { SOURCE_IDS, type SourceId } from "@/lib/sources";

export type PublicStats = {
  total: number;
  bySource: Partial<Record<SourceId, number>>;
  fetchedAt: string;
};

export async function getPublicStats(): Promise<PublicStats | null> {
  const db = getAdminDb();
  if (!db) return null;

  try {
    const approved = db.collection("opportunities").where("status", "==", "approved");
    const [totalSnap, ...sourceSnaps] = await Promise.all([
      approved.count().get(),
      ...SOURCE_IDS.map((source) => approved.where("source", "==", source).count().get()),
    ]);

    const bySource: Partial<Record<SourceId, number>> = {};
    SOURCE_IDS.forEach((source, i) => {
      bySource[source] = sourceSnaps[i].data().count;
    });

    return {
      total: totalSnap.data().count,
      bySource,
      fetchedAt: new Date().toISOString(),
    };
  } catch {
    // Aggregation failure (rules, network, cold credentials) — same contract as
    // missing credentials: callers use the non-numeric fallback copy.
    return null;
  }
}
