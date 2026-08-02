import Link from "next/link";
import { SectionShell } from "@/components/public/sections/SectionShell";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { getPublicStats } from "@/lib/server/publicStats";
import { SOURCE_IDS, SOURCE_META, sourceFaviconUrl } from "@/lib/sources";
import { SOURCE_CONTENT } from "@/lib/sources-content";

export const metadata = {
  title: "Nexora | Sources — Where Listings Come From",
  description:
    "Nexora aggregates student opportunities daily from Devpost, Kaggle, Codeforces, Adzuna, Jobicy, The Muse, and JSearch. Here's exactly what we pull from each.",
};

export const revalidate = 3600;

export default async function SourcesPage() {
  const stats = await getPublicStats();

  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">Sources</div>
          <h1>Where every listing comes from.</h1>
          <p style={{ marginTop: 16 }}>
            {stats
              ? `Nexora doesn't invent opportunities — it aggregates them. ${stats.total.toLocaleString()} live listings come from the seven platforms below, pulled daily, deduplicated, and linked back to their official pages.`
              : "Nexora doesn't invent opportunities — it aggregates them. Every listing comes from the seven platforms below, pulled daily, deduplicated, and linked back to its official page."}
          </p>
        </div>
      </section>

      <SectionShell
        kicker="The seven platforms"
        heading="What we pull, from where"
        sub="Each card says exactly what the pipeline takes from that platform — click through for live listings from that source."
      >
        <div className="public-grid">
          {SOURCE_IDS.map((id) => {
            const meta = SOURCE_META[id];
            const content = SOURCE_CONTENT[id];
            const count = stats?.bySource?.[id];
            const icon = sourceFaviconUrl(meta.domain);
            return (
              <Link href={`/sources/${id}`} className="nx-source-card reveal" key={id}>
                <div className="nx-source-card-head">
                  {icon ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={icon} alt="" width={22} height={22} loading="lazy" />
                  ) : (
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                      <circle cx="11" cy="11" r="8" />
                      <path d="m21 21-4.3-4.3" />
                    </svg>
                  )}
                  <h2>{meta.label}</h2>
                  {typeof count === "number" && count > 0 ? (
                    <span className="nx-source-count">{count.toLocaleString()} live</span>
                  ) : null}
                </div>
                <p>{content.what}</p>
                <span className="nx-source-card-more">See live listings →</span>
              </Link>
            );
          })}
        </div>
      </SectionShell>

      <CtaBand
        heading="One feed beats seven tabs"
        sub="Everything above lands in a single searchable feed with tracking built in — free while in beta."
        primaryHref="/opportunities"
        primaryLabel="Browse the live feed"
        secondaryHref="/register"
        secondaryLabel="Create free account"
      />
    </main>
  );
}
