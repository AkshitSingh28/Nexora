"use client";

// "AGGREGATED FROM" source marquee — the provenance band that replaces the old
// TrustedLogos ("trusted by thousands") claim with something verifiable: the
// actual platforms the pipeline aggregates from, with optional live per-source
// counts. CSS-driven marquee (duplicated track), paused on hover; reduced
// motion gets a static centered wrap via the global CSS policy.
import { SOURCE_IDS, SOURCE_META, type SourceId } from "@/lib/sources";
import { websiteLogoUrl } from "@/lib/hooks/useOpportunities";

type SourceMarqueeProps = {
  counts?: Partial<Record<SourceId, number>>;
  sourceIds?: readonly SourceId[];
  marginTop?: number;
};

function SourceMark({ id, count }: { id: SourceId; count?: number }) {
  const meta = SOURCE_META[id];
  const icon = meta.domain ? websiteLogoUrl(meta.domain) : "";
  return (
    <span className="nx-source-mark">
      {icon ? (
        // eslint-disable-next-line @next/next/no-img-element -- external favicon
        <img src={icon} alt="" width={18} height={18} loading="lazy" />
      ) : (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <circle cx="11" cy="11" r="8" />
          <path d="m21 21-4.3-4.3" />
        </svg>
      )}
      <span className="nx-source-label">{meta.label}</span>
      {typeof count === "number" && count > 0 ? (
        <span className="nx-source-count">{count.toLocaleString()}</span>
      ) : null}
    </span>
  );
}

export function SourceMarquee({ counts, sourceIds = SOURCE_IDS, marginTop }: SourceMarqueeProps) {
  const marks = sourceIds.map((id) => (
    <SourceMark id={id} count={counts?.[id]} key={id} />
  ));

  return (
    <div className="nx-source-band reveal" style={marginTop ? { marginTop } : undefined}>
      <div className="nx-source-kicker">Aggregated from</div>
      <div className="nx-marquee" role="list" aria-label="Opportunity sources">
        <div className="marquee-track">
          {marks}
          <span aria-hidden="true" className="nx-marquee-dup">
            {sourceIds.map((id) => (
              <SourceMark id={id} count={counts?.[id]} key={`dup-${id}`} />
            ))}
          </span>
        </div>
      </div>
    </div>
  );
}
