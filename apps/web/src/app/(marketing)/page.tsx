import Link from "next/link";
import { TrendingCarousel } from "@/components/public/TrendingCarousel";
import { LivePulseBadge } from "@/components/public/sections/LivePulseBadge";
import { RotatingWord } from "@/components/public/sections/RotatingWord";
import { SearchBar } from "@/components/public/sections/SearchBar";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import { GmailTrackerDemo } from "@/components/public/sections/GmailTrackerDemo";
import { SectionShell } from "@/components/public/sections/SectionShell";
import { StepSpine } from "@/components/public/sections/StepSpine";
import { FeedPreview } from "@/components/public/sections/FeedPreview";
import { TrackPipeline } from "@/components/public/sections/TrackPipeline";
import { ProfileStrength } from "@/components/public/sections/ProfileStrength";
import { HomeStats } from "@/components/public/sections/HomeStats";
import { CredibilityBand } from "@/components/public/sections/CredibilityBand";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { getPublicStats } from "@/lib/server/publicStats";
import { SOURCE_IDS } from "@/lib/sources";

// Real numbers in first-paint HTML; re-rendered by the hosting backend hourly.
export const revalidate = 3600;

// Single source of truth for the "N sources" claim — derived from the pipeline's
// source catalog so copy can never drift from what the marquee actually shows.
const SOURCE_COUNT = SOURCE_IDS.length;

const ROTATING_WORDS = ["hackathon", "internship", "competition", "research program", "project"];

// Real beta feedback goes here when collected (see /beta). The band renders
// nothing while this is empty — never ship placeholder quotes.
const BETA_QUOTES: { text: string; attribution: string; context?: string }[] = [];

export default async function HomePage() {
  const stats = await getPublicStats();

  return (
    <main>
      {/* Hero — aggregation-first, real numbers only */}
      <section className="hero container">
        <LivePulseBadge initialCount={stats?.total} />
        <h1>
          Every <RotatingWord words={ROTATING_WORDS} />
          <br />
          for students, in one place.
        </h1>
        <p>
          {stats
            ? `Nexora pulls ${stats.total.toLocaleString()} live opportunities from ${SOURCE_COUNT} sources into one searchable feed — refreshed daily.`
            : `Nexora pulls hundreds of live opportunities from ${SOURCE_COUNT} sources into one searchable feed — refreshed daily.`}
        </p>

        <SearchBar />

        <div className="categories">
          <Link href="/hackathons" className="cat-pill">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
            </svg>
            Hackathons
          </Link>
          <Link href="/internships" className="cat-pill">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z" />
            </svg>
            Internships
          </Link>
          <Link href="/competitions" className="cat-pill">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6m12 5h1.5a2.5 2.5 0 0 0 0-5H18M4 22h16M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22h10c0-1.76-.85-3.25-2.03-3.79-.5-.23-.97-.66-.97-1.21v-2.34M8 2h8v7a4 4 0 0 1-8 0V2z" />
            </svg>
            Competitions
          </Link>
          <Link href="/research-programs" className="cat-pill">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="12" cy="8" r="7" />
              <polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88" />
            </svg>
            Research
          </Link>
        </div>

        <SourceMarquee counts={stats?.bySource} marginTop={56} />
      </section>

      {/* How it works — real product slices, scroll-linked */}
      <SectionShell
        kicker="How it works"
        heading="From scattered tabs to one workflow"
        sub="Discover, track, and turn wins into proof — the same data and pipeline the dashboard runs on."
      >
        <StepSpine
          steps={[
            {
              id: "discover",
              kicker: "Step 1 — Discover",
              title: "One feed, every platform",
              body:
                "Opportunities from Devpost, Kaggle, Codeforces, Adzuna and more, pulled into a single searchable feed — deduplicated, quality-checked, and refreshed every day.",
              visual: <FeedPreview limit={3} />,
            },
            {
              id: "track",
              kicker: "Step 2 — Track",
              title: "From saved to offer, on one board",
              body:
                "Save anything and move it through the exact pipeline the dashboard uses — Saved to Applied to Interview to Offer — so deadlines never slip.",
              visual: <TrackPipeline />,
            },
            {
              id: "grow",
              kicker: "Step 3 — Grow",
              title: "Proof that travels",
              body:
                "Projects, achievements, and services become a public profile you share with one link — organizers and teams see what you actually shipped.",
              visual: <ProfileStrength />,
            },
          ]}
        />
        <div className="nx-cta-actions">
          <Link href="/how-it-works" className="btn btn-login">
            See the full workflow →
          </Link>
        </div>
      </SectionShell>

      {/* Live showcase — real cards, live counts */}
      <TrendingCarousel />

      {/* Gmail auto-tracker — the same self-running demo from /gmail-tracker */}
      <SectionShell
        kicker="Gmail auto-tracker"
        heading="Your inbox moves the cards for you"
        sub="Connect Gmail once and Nexora reads the confirmation, interview, and offer emails you already get — then advances the matching application for you. Opt-in, read-only, subject lines only."
      >
        <GmailTrackerDemo />
        <div className="nx-cta-actions">
          <Link href="/gmail-tracker" className="btn btn-login">
            See how it works →
          </Link>
        </div>
      </SectionShell>

      <section className="container reveal">
        <HomeStats initialTotal={stats?.total} />
      </section>

      <CredibilityBand
        quotes={BETA_QUOTES}
        facts={[`${SOURCE_COUNT} sources`, "Refreshed daily", "Free for students", "In open beta"]}
      />

      <CtaBand
        heading="Stop tab-hopping. Start applying."
        sub="Create a free account for the full live feed, the application tracker, and a public profile that proves your work."
        primaryHref="/register"
        primaryLabel="Create free account"
        secondaryHref="/how-it-works"
        secondaryLabel="See how it works"
      />
    </main>
  );
}
