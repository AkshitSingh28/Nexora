import { SectionShell } from "@/components/public/sections/SectionShell";
import { StepSpine } from "@/components/public/sections/StepSpine";
import { FeedPreview } from "@/components/public/sections/FeedPreview";
import { TrackPipeline } from "@/components/public/sections/TrackPipeline";
import { ProfileStrength } from "@/components/public/sections/ProfileStrength";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { getPublicStats } from "@/lib/server/publicStats";

export const metadata = {
  title: "Nexora | For Students",
  description:
    "Your entire opportunity radar: hackathons, internships, and competitions from 7 platforms in one feed, one tracker, and one public profile.",
};

export const revalidate = 3600;

export default async function StudentsPage() {
  const stats = await getPublicStats();

  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">For students</div>
          <h1>Your entire opportunity radar.</h1>
          <p style={{ marginTop: 16 }}>
            {stats
              ? `You shouldn't need seven tabs to run a career. ${stats.total.toLocaleString()} live opportunities, one tracker, and a profile that carries your proof — free while in beta.`
              : "You shouldn't need seven tabs to run a career. Hundreds of live opportunities, one tracker, and a profile that carries your proof — free while in beta."}
          </p>
        </div>
        <SourceMarquee counts={stats?.bySource} marginTop={40} />
      </section>

      <SectionShell
        kicker="The student workflow"
        heading="Find it, track it, prove it"
        sub="The same three surfaces you get on day one, shown with live data."
      >
        <StepSpine
          steps={[
            {
              id: "radar",
              kicker: "Radar",
              title: "Check one feed, not seven sites",
              body:
                "Hackathons, internships, and competitions arrive daily from the platforms you'd otherwise check by hand. Filter by format, search by keyword, save what fits.",
              visual: <FeedPreview limit={3} />,
            },
            {
              id: "pipeline",
              kicker: "Pipeline",
              title: "Applications that don't fall through cracks",
              body:
                "Every saved opportunity moves through a seven-stage pipeline with deadlines attached. When exam season hits, the tracker remembers what you'd forget.",
              visual: <TrackPipeline active="Applied" />,
            },
            {
              id: "proof",
              kicker: "Proof",
              title: "A profile that shows shipped work",
              body:
                "Projects, wins, and services build a public page you can put in any application. Organizers see evidence, not adjectives.",
              visual: <ProfileStrength />,
            },
          ]}
        />
      </SectionShell>

      <CtaBand
        heading="Start with the live feed"
        sub="Browse without an account. Create one when you want to save, track, and build your profile."
        primaryHref="/opportunities"
        primaryLabel="Browse opportunities"
        secondaryHref="/register"
        secondaryLabel="Create free account"
      />
    </main>
  );
}
