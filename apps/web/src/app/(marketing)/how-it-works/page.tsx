import Link from "next/link";
import { SectionShell } from "@/components/public/sections/SectionShell";
import { StepSpine } from "@/components/public/sections/StepSpine";
import { FeedPreview } from "@/components/public/sections/FeedPreview";
import { TrackPipeline } from "@/components/public/sections/TrackPipeline";
import { ProfileStrength } from "@/components/public/sections/ProfileStrength";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import { HomeStats } from "@/components/public/sections/HomeStats";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { getPublicStats } from "@/lib/server/publicStats";

export const metadata = {
  title: "Nexora | How It Works",
  description:
    "How Nexora works: one live feed aggregated from 7 platforms, an application tracker, and a public profile that proves your work.",
};

export const revalidate = 3600;

export default async function HowItWorksPage() {
  const stats = await getPublicStats();

  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">How it works</div>
          <h1>From scattered tabs to shipped work.</h1>
          <p style={{ marginTop: 16 }}>
            {stats
              ? `Nexora aggregates ${stats.total.toLocaleString()} live opportunities from 7 platforms, keeps your applications on one board, and turns finished work into a profile you can share.`
              : "Nexora aggregates hundreds of live opportunities from 7 platforms, keeps your applications on one board, and turns finished work into a profile you can share."}
          </p>
        </div>
        <SourceMarquee counts={stats?.bySource} marginTop={40} />
      </section>

      <SectionShell
        kicker="The workflow"
        heading="Three steps, all real product"
        sub="Everything below is the live product — real feed rows, the tracker's actual pipeline, and the profile system — not marketing mockups."
      >
        <StepSpine
          steps={[
            {
              id: "discover",
              kicker: "Step 1 — Discover",
              title: "One feed, every platform",
              body:
                "The sourcing pipeline pulls hackathons from Devpost, competitions from Kaggle and Codeforces, and internships from Adzuna, Jobicy and more — every day. Listings are deduplicated and quality-checked, and each one keeps its provenance so you can see exactly where it came from. Search and filter by format instead of checking seven sites by hand.",
              visual: <FeedPreview limit={4} />,
            },
            {
              id: "track",
              kicker: "Step 2 — Track",
              title: "Every application on one board",
              body:
                "Saving an opportunity puts it in your tracker. Move it through the same seven-stage pipeline the dashboard uses — from Saved through Applied, Interview and Offer — with deadlines and notes attached, so nothing lives in a spreadsheet or your memory. The Gmail auto-tracker can even move stages for you.",
              visual: <TrackPipeline />,
            },
            {
              id: "grow",
              kicker: "Step 3 — Grow",
              title: "Work that proves itself",
              body:
                "Completed projects, achievements, and freelance services build a public profile with one shareable link. Connect GitHub, link deployments, and let organizers and teams see shipped work instead of a resume claim.",
              visual: <ProfileStrength />,
            },
          ]}
        />
        <div className="nx-cta-actions">
          <Link href="/opportunities" className="btn btn-signup">
            Browse the live feed
          </Link>
          <Link href="/register" className="btn btn-login">
            Create your profile
          </Link>
        </div>
      </SectionShell>

      <section className="container reveal">
        <HomeStats initialTotal={stats?.total} />
      </section>

      <CtaBand
        heading="See it with your own data"
        sub="A free account gets you the full feed, the tracker, and a public profile — no payment features, no lock-in."
        primaryHref="/register"
        primaryLabel="Create free account"
        secondaryHref="/opportunities"
        secondaryLabel="Browse opportunities first"
      />
    </main>
  );
}
