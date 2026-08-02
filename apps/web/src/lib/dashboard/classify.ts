// Opportunity status classification ported from v2-dashboard.js (classifyOpportunity).
import type { OpportunityDoc } from "@/lib/hooks/useOpportunities";

const OPPORTUNITY_PLATFORMS = [
  "internshala.com", "unstop.com", "internhq", "devfolio.co", "devpost.com", "mlh.io",
  "theforage.com", "amazon.jobs", "jobs.apple.com", "apple.com/careers",
  "jobs.dell.com", "dell.com/careers", "careers.google.com", "google.com/about/careers",
  "wellfound.com", "angel.co", "linkedin.com/jobs", "naukri.com", "volunteerhq.org", "urop.mit.edu",
];

function clean(v: unknown): string {
  return v == null ? "" : String(v).trim();
}

function parseDateValue(raw?: string): Date | null {
  if (!raw) return null;
  const d = new Date(raw);
  return Number.isNaN(d.getTime()) ? null : d;
}

export function isPlatformUrl(url?: string): boolean {
  const u = clean(url).toLowerCase();
  return !!u && OPPORTUNITY_PLATFORMS.some((p) => u.includes(p));
}

export type OppStatus = { kind: string; badgeClass: string; label: string; sublabel: string };

export function classifyOpportunity(item: OpportunityDoc): OppStatus {
  const rawDeadline = clean(item.deadline || (item.endDate as string) || (item.deadlineDate as string));
  const url = (item.website || item.officialUrl || "") as string;
  const deadlineDate = parseDateValue(rawDeadline);
  if (deadlineDate) {
    const daysLeft = Math.ceil((deadlineDate.getTime() - Date.now()) / 86400000);
    const dateStr = deadlineDate.toLocaleDateString("default", { day: "numeric", month: "short" });
    if (daysLeft < 0) return { kind: "fixed", badgeClass: "urgent", label: "Ended", sublabel: "Deadline passed" };
    return {
      kind: "fixed",
      badgeClass: daysLeft <= 15 ? "urgent" : "stable",
      label: `${daysLeft} day${daysLeft === 1 ? "" : "s"} left`,
      sublabel: `Deadline: ${dateStr}`,
    };
  }
  if (/\btba\b|announce|not announced|verify|to be /i.test(rawDeadline)) {
    return { kind: "tba", badgeClass: "stable", label: "Date TBA", sublabel: "Next date not announced" };
  }
  if ((item.opportunityType as string) === "platform" || item.isPlatform || isPlatformUrl(url)) {
    return { kind: "platform", badgeClass: "platform", label: "Explore Platform", sublabel: "Many roles inside" };
  }
  return { kind: "open", badgeClass: "stable", label: "Always Open", sublabel: "Apply anytime" };
}
