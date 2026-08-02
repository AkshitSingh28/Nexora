"use client";

// Fetches approved opportunities from Firestore via TanStack Query. Replaces the
// imperative fetch in public-opportunities.js. Cached across the marketing pages.
import { useQuery } from "@tanstack/react-query";
import { collection, getDocs, query, where } from "firebase/firestore";
import { db } from "@/lib/firebase/client";

export type OpportunityDoc = {
  id: string;
  title?: string;
  tag?: string;
  category?: string;
  mode?: string;
  meta?: string;
  focus?: string;
  eligibility?: string;
  subtitle?: string;
  website?: string;
  officialUrl?: string;
  logo?: string;
  deadline?: string;
  prize?: string;
  prizePool?: string;
  stipend?: string;
  grant?: string;
  reward?: string;
  fee?: string;
  // Written by the sourcing pipeline (link_app/functions): which platform this
  // opportunity was aggregated from ('devpost' | 'kaggle' | ...). Absent on
  // manually submitted opportunities.
  source?: string;
  sourceType?: string;
  campusEventId?: string;
  registrationType?: string;
  hostedByNexora?: boolean;
  updatedAt?: { seconds?: number };
  [key: string]: unknown;
};

// Strict internship gate, mirrored in link_app (lib/app_core.dart and
// functions/index.js). The job-board APIs behind the internship adapters
// return loose matches (full-time graduate/trainee roles, plain developer
// listings) and the adapters hardcode focus/subtitle to "Internship", so
// those fields are poisoned. The only field the source itself authored is the
// TITLE: keep an auto-sourced internship-tagged row only when its title
// literally says intern/internship (word-bounded, so "international" and
// "internal" don't count). Rows without `source` (manually added) are never
// touched.
const INTERN_TITLE_RE = /\bintern(ship)?s?\b/i;

function isLeakedNonInternship(item: OpportunityDoc): boolean {
  if (!item.source) return false;
  if (!/intern/i.test(String(item.tag || item.category || ""))) return false;
  return !INTERN_TITLE_RE.test(String(item.title || ""));
}

async function fetchOpportunities(): Promise<OpportunityDoc[]> {
  try {
    const q = query(collection(db, "opportunities"), where("status", "==", "approved"));
    const snapshot = await getDocs(q);
    const rows = snapshot.docs.map((d) => ({ id: d.id, ...(d.data() as object) })) as OpportunityDoc[];
    return rows.filter((item) => !isLeakedNonInternship(item));
  } catch (error) {
    console.error("Error fetching opportunities:", error);
    return [];
  }
}

export function useOpportunities() {
  return useQuery({
    queryKey: ["opportunities", "approved"],
    queryFn: fetchOpportunities,
  });
}

// ---- Shared presentation helpers (ported from public-opportunities.js) -----

export function getListedReward(item: OpportunityDoc): { label: string; value: string } {
  if (item.prize || item.prizePool)
    return { label: "Prize Pool", value: (item.prize || item.prizePool) as string };
  if (item.stipend) return { label: "Stipend", value: item.stipend };
  if (item.grant) return { label: "Grant", value: item.grant };
  if (item.reward) return { label: "Reward", value: item.reward };
  if (item.fee) return { label: "Fee", value: item.fee };
  return { label: "Details", value: "Official listing" };
}

export function normalizeUrl(url?: string): string {
  if (!url) return "";
  const clean = url.trim();
  return /^https?:\/\//i.test(clean) ? clean : `https://${clean}`;
}

// The opportunity's outbound website (normalized), or "" if none is set.
export function opportunityUrl(item: OpportunityDoc): string {
  return normalizeUrl(item.website || item.officialUrl);
}

// Deterministic 85–95% "match" score from the title (ported from renderDiscoverCard).
export function matchScore(title?: string): number {
  const t = title || "";
  let h = 0;
  for (let i = 0; i < t.length; i++) h = (h * 31 + t.charCodeAt(i)) | 0;
  return 85 + (Math.abs(h) % 11);
}

export function initials(value?: string, fallback = "NX"): string {
  return String(value || fallback).slice(0, 2).toUpperCase();
}

export function websiteLogoUrl(website?: string): string {
  const url = normalizeUrl(website);
  if (!url) return "";
  try {
    const hostname = new URL(url).hostname.replace(/^www\./, "");
    return `https://www.google.com/s2/favicons?domain=${encodeURIComponent(hostname)}&sz=128`;
  } catch {
    return "";
  }
}

export function formatDeadline(deadline?: string): string {
  if (!deadline) return "Apply anytime";
  try {
    const date = new Date(deadline);
    if (Number.isNaN(date.getTime())) return deadline;
    return (
      "Apply by " +
      date.toLocaleDateString("en-US", { day: "numeric", month: "short", year: "numeric" })
    );
  } catch {
    return deadline;
  }
}

// Shared tag/category matcher (used by FeedPreview, CategoryLiveCount, grids).
export function categoryMatches(item: OpportunityDoc, category?: string): boolean {
  if (!category || category === "All") return true;
  const tag = String(item.tag || item.category || "").toLowerCase();
  return tag.includes(category.toLowerCase());
}

export function modeMatches(item: OpportunityDoc, activeMode: string): boolean {
  if (activeMode === "All") return true;
  const m = (item.mode || item.meta || "").toLowerCase();
  if (activeMode === "Online") return /online|remote|virtual/.test(m);
  if (activeMode === "In-person") return /person|onsite|on-site|local/.test(m);
  if (activeMode === "Hybrid") return m.includes("hybrid");
  return true;
}
