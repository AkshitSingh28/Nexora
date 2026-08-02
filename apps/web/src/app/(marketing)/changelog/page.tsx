import { SectionShell } from "@/components/public/sections/SectionShell";
import { CtaBand } from "@/components/public/sections/CtaBand";

export const metadata = {
  title: "Nexora | Changelog",
  description: "What shipped on Nexora, month by month.",
};

// Maintained by hand — newest first. Only list things users can actually touch.
const ENTRIES = [
  {
    date: "Jul 2026",
    title: "Public site redesign",
    body: "The whole public site rebuilt around what Nexora actually does: live aggregation from 7 platforms, with real counts, source provenance on every listing, and per-source pages.",
  },
  {
    date: "Jul 2026",
    title: "Source provenance",
    body: "Every aggregated listing now shows which platform it came from — on cards, in the feed, and on category pages.",
  },
  {
    date: "Jul 2026",
    title: "Opportunity sourcing went automatic",
    body: "Listings from the sourcing pipeline now go live daily without waiting on manual review. Manually submitted opportunities still go through review.",
  },
  {
    date: "Jun 2026",
    title: "7-source opportunity pipeline",
    body: "Daily aggregation from Devpost, Codeforces, Kaggle, Adzuna, Jobicy, The Muse, and JSearch — deduplicated and quality-gated.",
  },
  {
    date: "Jun 2026",
    title: "Web dashboard",
    body: "The full dashboard came to the web: discover feed, application tracker, profile, notifications, settings, and the freelance section.",
  },
  {
    date: "Jun 2026",
    title: "Freelance marketplace",
    body: "Service packs, gig posts, work briefs, requests, reviews gated to completed work, and messaging with block and report — no payment features by design.",
  },
  {
    date: "Jun 2026",
    title: "Freelance gig sourcing",
    body: "Real freelance gigs aggregated daily from RemoteOK, Remotive, and Arbeitnow.",
  },
];

export default function ChangelogPage() {
  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">Changelog</div>
          <h1>What shipped.</h1>
          <p style={{ marginTop: 16 }}>
            A plain record of what landed and when. For what&apos;s coming, see the{" "}
            <a href="/roadmap" style={{ color: "var(--brand-blue)" }}>roadmap</a>.
          </p>
        </div>
      </section>

      <SectionShell kicker="History" heading="Recent releases" align="left">
        <div className="nx-changelog">
          {ENTRIES.map((e) => (
            <article className="nx-changelog-entry reveal" key={e.date + e.title}>
              <div className="nx-changelog-date">{e.date}</div>
              <div className="nx-changelog-body">
                <h3>{e.title}</h3>
                <p>{e.body}</p>
              </div>
            </article>
          ))}
        </div>
      </SectionShell>

      <CtaBand
        heading="Help decide what ships next"
        sub="Beta feedback sets the priorities — join free and tell us what's missing."
        primaryHref="/register"
        primaryLabel="Join the beta"
        secondaryHref="/roadmap"
        secondaryLabel="See the roadmap"
      />
    </main>
  );
}
