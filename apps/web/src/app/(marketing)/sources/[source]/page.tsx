import Link from "next/link";
import { notFound } from "next/navigation";
import { SectionShell } from "@/components/public/sections/SectionShell";
import { FeedPreview } from "@/components/public/sections/FeedPreview";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { getPublicStats } from "@/lib/server/publicStats";
import { SOURCE_IDS, SOURCE_META, isSourceId, sourceFaviconUrl } from "@/lib/sources";
import { SOURCE_CONTENT } from "@/lib/sources-content";

export const revalidate = 3600;

export function generateStaticParams() {
  return SOURCE_IDS.map((source) => ({ source }));
}

export async function generateMetadata({ params }: { params: Promise<{ source: string }> }) {
  const { source } = await params;
  if (!isSourceId(source)) return { title: "Nexora | Sources" };
  const meta = SOURCE_META[source];
  return {
    title: `Nexora | ${meta.label} Opportunities`,
    description: `Live student opportunities aggregated from ${meta.label} — pulled daily, quality-checked, and linked to the official listings.`,
  };
}

export default async function SourceDetailPage({
  params,
}: {
  params: Promise<{ source: string }>;
}) {
  const { source } = await params;
  if (!isSourceId(source)) notFound();

  const meta = SOURCE_META[source];
  const content = SOURCE_CONTENT[source];
  const stats = await getPublicStats();
  const count = stats?.bySource?.[source];
  const icon = sourceFaviconUrl(meta.domain);

  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">
            <Link href="/sources" style={{ color: "inherit" }}>
              Sources
            </Link>{" "}
            / {meta.label}
          </div>
          <h1 style={{ display: "inline-flex", alignItems: "center", gap: 16 }}>
            {icon ? (
              // eslint-disable-next-line @next/next/no-img-element
              <img src={icon} alt="" width={40} height={40} style={{ borderRadius: 8 }} />
            ) : null}
            {meta.label}
          </h1>
          <p style={{ marginTop: 16 }}>
            {typeof count === "number" && count > 0 ? (
              <>
                <strong style={{ color: "var(--text-pure)" }}>
                  {count.toLocaleString()} live listings
                </strong>{" "}
                from {meta.label} are in the Nexora feed right now.
              </>
            ) : (
              content.zeroState
            )}
          </p>
        </div>
      </section>

      <SectionShell kicker="The platform" heading={`What ${meta.label} is`} align="left">
        <p className="nx-sub" style={{ marginTop: 0 }}>{content.what}</p>
      </SectionShell>

      <SectionShell kicker="The pipeline" heading="What Nexora pulls" align="left">
        <p className="nx-sub" style={{ marginTop: 0, marginBottom: "var(--space-8)" }}>
          {content.pulls} Refreshed daily; duplicates and dead links are dropped before anything
          reaches the feed.
        </p>
        <FeedPreview source={source} limit={5} />
        <div className="nx-cta-actions" style={{ marginTop: "var(--space-8)", justifyContent: "flex-start" }}>
          <Link href={content.categoryHref} className="btn btn-login">
            Browse all {content.categoryLabel} →
          </Link>
        </div>
      </SectionShell>

      <CtaBand
        heading={`Track ${meta.label} opportunities automatically`}
        sub="Save any listing into your tracker and it carries its provenance with it."
        primaryHref="/register"
        primaryLabel="Create free account"
        secondaryHref="/sources"
        secondaryLabel="All sources"
      />
    </main>
  );
}
