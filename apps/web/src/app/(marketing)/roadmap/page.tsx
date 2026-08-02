import { SectionShell } from "@/components/public/sections/SectionShell";
import { CtaBand } from "@/components/public/sections/CtaBand";

export const metadata = {
  title: "Nexora | Roadmap",
  description: "Where Nexora is headed: what's shipped, what's being built, and what's planned.",
};

// Honest, maintained by hand. Move items between lists as reality changes —
// never list something as shipped that users can't touch today.
const SHIPPED = [
  "Daily aggregation pipeline across 7 platforms (Devpost, Codeforces, Kaggle, Adzuna, Jobicy, The Muse, JSearch)",
  "Live opportunity feed with search, category and format filters",
  "Application tracker with a seven-stage pipeline",
  "Public profiles with projects, achievements, and share links",
  "Freelance section: service packs, gig posts, and work briefs",
  "Gmail auto-tracker (mobile app setup)",
  "Welcome and verification emails",
];

const IN_PROGRESS = [
  "Source provenance across every surface (badges, per-source counts)",
  "Site-wide redesign with live-data sections",
  "Opportunity quality pass: better dedup and title cleanup",
];

const PLANNED = [
  "In-app messaging on the web dashboard",
  "Richer organizer tools for posted events",
  "More sources and regional coverage",
];

function RoadmapList({ kicker, heading, items }: { kicker: string; heading: string; items: string[] }) {
  return (
    <article className="public-card reveal">
      <div className="card-kicker">{kicker}</div>
      <h2>{heading}</h2>
      <ul>
        {items.map((item) => (
          <li key={item}>{item}</li>
        ))}
      </ul>
    </article>
  );
}

export default function RoadmapPage() {
  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">Roadmap</div>
          <h1>Where Nexora is headed.</h1>
          <p style={{ marginTop: 16 }}>
            A plain list — what you can use today, what we&apos;re building now, and what&apos;s
            next. If something here matters to you, tell us and it moves up.
          </p>
        </div>
      </section>

      <SectionShell kicker="Status" heading="Shipped, building, planned" align="left">
        <div className="public-grid">
          <RoadmapList kicker="Shipped" heading="Live today" items={SHIPPED} />
          <RoadmapList kicker="In progress" heading="Being built now" items={IN_PROGRESS} />
          <RoadmapList kicker="Planned" heading="Up next" items={PLANNED} />
        </div>
      </SectionShell>

      <CtaBand
        heading="Want to shape what's next?"
        sub="Beta users' feedback decides priorities — join and tell us what's missing."
        primaryHref="/beta"
        primaryLabel="About the beta"
        secondaryHref="/contact"
        secondaryLabel="Send feedback"
      />
    </main>
  );
}
