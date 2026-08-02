// Canonical metadata for the opportunity sourcing pipeline (Cloud Functions in
// link_app/functions/index.js write `source: <id>` on every sourced doc).
// `domain` feeds websiteLogoUrl() for a real favicon; JSearch is a RapidAPI
// aggregator with no meaningful brand favicon, so it renders as a text wordmark
// (domain: null) — never a fake logo.

export const SOURCE_IDS = [
  "devpost",
  "codeforces",
  "kaggle",
  "adzuna",
  "jobicy",
  "themuse",
  "jsearch",
  "codechef",
  "atcoder",
  "leetcode",
  "findwork",
  "jooble",
  "careerjet",
  "unstop",
] as const;

export type SourceId = (typeof SOURCE_IDS)[number];

export type SourceMeta = {
  label: string;
  domain: string | null;
};

export const SOURCE_META: Record<SourceId, SourceMeta> = {
  devpost: { label: "Devpost", domain: "devpost.com" },
  codeforces: { label: "Codeforces", domain: "codeforces.com" },
  kaggle: { label: "Kaggle", domain: "kaggle.com" },
  adzuna: { label: "Adzuna", domain: "adzuna.com" },
  jobicy: { label: "Jobicy", domain: "jobicy.com" },
  themuse: { label: "The Muse", domain: "themuse.com" },
  jsearch: { label: "JSearch", domain: null },
  codechef: { label: "CodeChef", domain: "codechef.com" },
  atcoder: { label: "AtCoder", domain: "atcoder.jp" },
  leetcode: { label: "LeetCode", domain: "leetcode.com" },
  findwork: { label: "Findwork", domain: "findwork.dev" },
  jooble: { label: "Jooble", domain: "jooble.org" },
  careerjet: { label: "Careerjet", domain: "careerjet.co.in" },
  unstop: { label: "Unstop", domain: "unstop.com" },
};

export function isSourceId(value: unknown): value is SourceId {
  return typeof value === "string" && (SOURCE_IDS as readonly string[]).includes(value);
}

// Server-safe favicon URL for a bare domain (websiteLogoUrl in useOpportunities
// is client-only — it lives in a "use client" module).
export function sourceFaviconUrl(domain: string | null): string {
  if (!domain) return "";
  return `https://www.google.com/s2/favicons?domain=${encodeURIComponent(domain)}&sz=128`;
}
