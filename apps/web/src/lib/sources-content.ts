// Editorial content for the /sources pages. Every claim here must stay true to
// the actual pipeline adapters in link_app/functions/index.js — if an adapter
// changes, update this copy. No invented numbers; live counts come from
// getPublicStats().bySource at render time.
import type { SourceId } from "@/lib/sources";

export type SourceContent = {
  /** What the platform is, in one honest sentence. */
  what: string;
  /** What Nexora's pipeline actually pulls from it. */
  pulls: string;
  /** Which category page its listings land on. */
  categoryHref: string;
  categoryLabel: string;
  /** Shown when the live count is zero — honest, not evasive. */
  zeroState: string;
};

export const SOURCE_CONTENT: Record<SourceId, SourceContent> = {
  devpost: {
    what: "Devpost is where most online and university hackathons are hosted — teams register, submit projects, and win there.",
    pulls: "Open and upcoming hackathons, with their original thumbnails and submission windows. Each listing links straight to the official Devpost page, so you always register at the source.",
    categoryHref: "/hackathons",
    categoryLabel: "hackathons",
    zeroState: "No Devpost hackathons passed today's quality gate — the pipeline checks again daily.",
  },
  codeforces: {
    what: "Codeforces runs the world's most active competitive-programming contests, with a public rating system.",
    pulls: "Upcoming rated rounds (contests that haven't started yet), tagged as competitions. You compete on Codeforces itself — Nexora keeps the schedule on your radar.",
    categoryHref: "/competitions",
    categoryLabel: "competitions",
    zeroState: "No upcoming Codeforces rounds are announced right now — new rounds appear here as soon as they're scheduled.",
  },
  kaggle: {
    what: "Kaggle is the home of data-science competitions — real datasets, public leaderboards, and prize pools from real companies.",
    pulls: "Active competitions with their prize details, tagged as competitions. Evergreen tutorials are filtered out where possible so what you see is worth entering.",
    categoryHref: "/competitions",
    categoryLabel: "competitions",
    zeroState: "No Kaggle competitions passed today's quality gate — the pipeline checks again daily.",
  },
  adzuna: {
    what: "Adzuna is a job-search engine that indexes listings from thousands of employer sites and boards, with strong India coverage.",
    pulls: "Student and entry-level internships, with location and stipend details kept intact. Listings link to the original posting.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "No Adzuna internships passed today's quality gate — the pipeline checks again daily.",
  },
  jobicy: {
    what: "Jobicy specializes in remote jobs across tech and design, including internship-tagged roles.",
    pulls: "Remote internship listings, with company logos where Jobicy provides them. Everything links back to the original posting.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "No Jobicy listings passed today's quality gate — the pipeline checks again daily.",
  },
  themuse: {
    what: "The Muse is a career platform where companies publish roles alongside team and culture profiles.",
    pulls: "Internship-category roles from its public API, tagged as internships and linked to the original posting.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "The Muse integration is live, but no listings passed the quality gate today — the pipeline checks daily.",
  },
  jsearch: {
    what: "JSearch aggregates job listings from Google Jobs — which itself indexes most major job boards and employer career pages.",
    pulls: "Internship searches across that index, with employer logos where available. It's an aggregator of aggregators — wide coverage, quality-gated before anything reaches the feed.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "The JSearch integration is live, but no listings passed the quality gate today — the pipeline checks daily.",
  },
  codechef: {
    what: "CodeChef runs some of the most popular competitive-programming contests in India, with monthly rated rounds and beginner-friendly challenges.",
    pulls: "Upcoming contests with their start and end dates, tagged as competitions. You compete on CodeChef itself — Nexora keeps the schedule on your radar.",
    categoryHref: "/competitions",
    categoryLabel: "competitions",
    zeroState: "No upcoming CodeChef contests are listed right now — new rounds appear here as soon as they're scheduled.",
  },
  atcoder: {
    what: "AtCoder is Japan's leading competitive-programming platform, running high-quality rated contests open to competitors worldwide.",
    pulls: "Upcoming contests with their dates, tagged as competitions. You compete on AtCoder itself — Nexora surfaces the schedule.",
    categoryHref: "/competitions",
    categoryLabel: "competitions",
    zeroState: "No upcoming AtCoder contests are announced right now — they appear here as soon as the schedule is published.",
  },
  leetcode: {
    what: "LeetCode runs weekly and biweekly coding contests used by students to sharpen interview and algorithm skills.",
    pulls: "Upcoming contests with their start times, tagged as competitions and linked to the official contest page.",
    categoryHref: "/competitions",
    categoryLabel: "competitions",
    zeroState: "No upcoming LeetCode contests are listed right now — new ones appear here on their weekly cadence.",
  },
  findwork: {
    what: "Findwork.dev is a curated job board focused on software and tech roles, including internships and entry-level positions.",
    pulls: "Internship-tagged roles with employer logos where available, linked back to the original posting.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "No Findwork internships passed today's quality gate — the pipeline checks again daily.",
  },
  jooble: {
    what: "Jooble is a global job-search engine that aggregates listings from thousands of sites, with strong India coverage.",
    pulls: "Internship and entry-level roles searched in India, linked to the original posting. Freelance and contract work from Jooble also feeds the Find Work page.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "No Jooble internships passed today's quality gate — the pipeline checks again daily.",
  },
  careerjet: {
    what: "Careerjet is a job-search engine indexing employer sites and boards across the world, localised for India (en_IN).",
    pulls: "Internship and trainee roles in India, linked to the original posting. Careerjet freelance/contract work also feeds the Find Work page.",
    categoryHref: "/internships",
    categoryLabel: "internships",
    zeroState: "No Careerjet internships passed today's quality gate — the pipeline checks again daily.",
  },
  unstop: {
    what: "Unstop (formerly Dare2Compete) is India's largest student platform for hackathons, competitions, and campus opportunities.",
    pulls: "Open hackathons from Unstop's public listings, tagged as hackathons and linked back to the official Unstop page where you register.",
    categoryHref: "/hackathons",
    categoryLabel: "hackathons",
    zeroState: "No Unstop hackathons passed today's quality gate — the pipeline checks again daily.",
  },
};
