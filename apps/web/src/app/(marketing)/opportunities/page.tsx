import { Suspense } from "react";
import { OpportunityGrid } from "@/components/public/OpportunityGrid";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";
import { CategoryLiveCount } from "@/components/public/sections/CategoryLiveCount";
import { getPublicStats } from "@/lib/server/publicStats";

export const metadata = {
  title: "Nexora | Browse Opportunities",
  description:
    "Every live student opportunity on Nexora — hackathons, internships, and competitions aggregated daily from 7 platforms.",
};

export const revalidate = 3600;

export default async function OpportunitiesPage() {
  const stats = await getPublicStats();

  return (
    <>
      <main>
        <section className="container section">
          <div className="page-intro">
            <h1>Opportunities</h1>
            <p>
              {stats
                ? `${stats.total.toLocaleString()} live opportunities, aggregated daily from 7 platforms and refreshed so nothing here is expired.`
                : "The full live feed — aggregated daily from 7 platforms and refreshed so nothing here is expired."}
            </p>
            <CategoryLiveCount category="All" label="opportunities" />
          </div>
          <Suspense fallback={null}>
            <OpportunityGrid />
          </Suspense>
        </section>
      </main>

      <section className="container" style={{ paddingBottom: "var(--section-y)" }}>
        <SourceMarquee counts={stats?.bySource} />
      </section>
    </>
  );
}
