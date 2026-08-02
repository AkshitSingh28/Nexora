"use client";

// Shared opportunity logo: favicon from the opportunity's website (Google s2),
// falling back to initials. Used by the Discover card and the dashboard "Matched
// for You" list so they render identical logos. `wrapClass` lets each caller keep
// its own CSS box (.opp-logo-wrap for Discover, .match-logo for the widget).
import { useState } from "react";
import { initials, websiteLogoUrl, type OpportunityDoc } from "@/lib/hooks/useOpportunities";

export function OpportunityLogo({
  item,
  wrapClass = "opp-logo-wrap",
}: {
  item: OpportunityDoc;
  wrapClass?: string;
}) {
  // `logo` may hold a real image URL (event thumbnail / company logo from the
  // sourcing pipeline) or short initials. Only treat it as an image when it is
  // an actual URL/asset path; otherwise it is the initials fallback text.
  const logoIsImage =
    !!item.logo && (item.logo.startsWith("http") || item.logo.startsWith("assets/"));
  const label = logoIsImage
    ? initials(item.title || item.category || item.tag)
    : initials(item.logo || item.title || item.category || item.tag);
  const direct = logoIsImage
    ? item.logo
    : websiteLogoUrl(item.website || item.officialUrl);
  const [failed, setFailed] = useState(false);

  if (!direct || failed) {
    return (
      <div className={`${wrapClass} fallback`}>
        <span>{label}</span>
      </div>
    );
  }
  return (
    <div className={wrapClass}>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={direct} alt="" loading="lazy" decoding="async" referrerPolicy="no-referrer" onError={() => setFailed(true)} />
      <span>{label}</span>
    </div>
  );
}
