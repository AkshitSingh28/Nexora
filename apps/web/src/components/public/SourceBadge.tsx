// Small provenance pill: favicon + source label ("Devpost", "Kaggle", ...).
// Renders nothing when the opportunity has no recognized `source` (manually
// submitted docs) — provenance is only ever claimed when it is real. JSearch has
// no brand favicon (RapidAPI aggregator) so it renders label-only.
import { SOURCE_META, isSourceId } from "@/lib/sources";
import { websiteLogoUrl } from "@/lib/hooks/useOpportunities";

export function SourceBadge({ source }: { source?: string }) {
  if (!isSourceId(source)) return null;
  const meta = SOURCE_META[source];
  const icon = meta.domain ? websiteLogoUrl(meta.domain) : "";

  return (
    <span className="source-badge" title={`Aggregated from ${meta.label}`}>
      {icon ? (
        // eslint-disable-next-line @next/next/no-img-element -- favicon, tiny, external host
        <img src={icon} alt="" width={14} height={14} loading="lazy" />
      ) : null}
      {meta.label}
    </span>
  );
}
