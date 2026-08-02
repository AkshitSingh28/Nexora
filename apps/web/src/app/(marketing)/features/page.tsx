import Link from "next/link";
import { SectionShell } from "@/components/public/sections/SectionShell";
import { FeedPreview } from "@/components/public/sections/FeedPreview";
import { TrackPipeline } from "@/components/public/sections/TrackPipeline";
import { ProfileStrength } from "@/components/public/sections/ProfileStrength";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { getPublicStats } from "@/lib/server/publicStats";

export const metadata = {
  title: "Nexora | Features",
  description:
    "The four surfaces of Nexora: a live aggregated feed, an application tracker, proof profiles, and a student freelance marketplace.",
};

export const revalidate = 3600;

export default async function FeaturesPage() {
  const stats = await getPublicStats();

  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">Features</div>
          <h1>Four surfaces, one workflow.</h1>
          <p style={{ marginTop: 16 }}>
            {stats
              ? `Everything below runs on live data — starting with ${stats.total.toLocaleString()} opportunities aggregated from 7 platforms.`
              : "Everything below runs on live data — starting with hundreds of opportunities aggregated from 7 platforms."}
          </p>
        </div>
        <SourceMarquee counts={stats?.bySource} marginTop={40} />
      </section>

      <SectionShell
        kicker="Discovery"
        heading="A live feed, not a directory"
        sub="Aggregated daily from Devpost, Kaggle, Codeforces, Adzuna, Jobicy and more — deduplicated, quality-checked, provenance kept."
        align="left"
      >
        <div className="nx-feature-split">
          <ul className="nx-feature-points">
            <li>No expired listings — the pipeline replaces stale entries every day</li>
            <li>Filter by format (online, in-person, hybrid) and search by keyword</li>
            <li>Every listing links to its official page, with the source shown</li>
          </ul>
          <FeedPreview limit={3} />
        </div>
      </SectionShell>

      <SectionShell
        kicker="Tracker"
        heading="Applications on one board"
        sub="The seven-stage pipeline below is the dashboard's real taxonomy, not an illustration."
        align="left"
      >
        <div className="nx-feature-split">
          <ul className="nx-feature-points">
            <li>Save any opportunity and it enters your pipeline with its deadline</li>
            <li>Move stages with one click; counts stay in sync everywhere</li>
            <li>
              The <Link href="/gmail-tracker">Gmail auto-tracker</Link> can detect updates and
              move stages for you
            </li>
          </ul>
          <TrackPipeline active="Interview" />
        </div>
      </SectionShell>

      <SectionShell
        kicker="Proof profiles"
        heading="A public page of shipped work"
        sub="Projects, achievements, and links in one shareable profile."
        align="left"
      >
        <div className="nx-feature-split">
          <ul className="nx-feature-points">
            <li>One link that carries your whole portfolio</li>
            <li>Connect GitHub and live deployments as evidence</li>
            <li>You choose what&apos;s public</li>
          </ul>
          <ProfileStrength />
        </div>
      </SectionShell>

      <SectionShell
        kicker="Freelance"
        heading="A student marketplace without payments"
        sub="Offer services, post gigs, and build reputation — no money changes hands on Nexora."
        align="left"
      >
        <div className="public-grid">
          <article className="public-card reveal">
            <div className="card-kicker">Services</div>
            <h2>Service packs and requests</h2>
            <p>
              Publish what you can build and receive structured requests. Agreements stay
              informational — Nexora never handles payment.
            </p>
          </article>
          <article className="public-card reveal">
            <div className="card-kicker">Reputation</div>
            <h2>Reviews gated to real work</h2>
            <p>
              A review can only follow a completed request or gig between the two people involved
              — reputation you can&apos;t buy.
            </p>
          </article>
          <article className="public-card reveal">
            <div className="card-kicker">Safety</div>
            <h2>Messaging with guardrails</h2>
            <p>
              Built-in threads with block and report. Freelance gigs are also sourced daily from
              RemoteOK, Remotive, and Arbeitnow.
            </p>
          </article>
        </div>
        <div className="nx-cta-actions" style={{ marginTop: "var(--space-8)" }}>
          <Link href="/register" className="btn btn-login">
            Explore freelance in the dashboard →
          </Link>
        </div>
      </SectionShell>

      <CtaBand
        heading="Use all four, free"
        sub="One account covers the feed, tracker, profile, and freelance tools — free while in beta."
        primaryHref="/register"
        primaryLabel="Create free account"
        secondaryHref="/opportunities"
        secondaryLabel="Browse the feed first"
      />
    </main>
  );
}
