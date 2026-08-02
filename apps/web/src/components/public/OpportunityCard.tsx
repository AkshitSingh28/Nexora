"use client";

import { useState } from "react";
import {
  getListedReward,
  formatDeadline,
  initials,
  websiteLogoUrl,
  normalizeUrl,
  type OpportunityDoc,
} from "@/lib/hooks/useOpportunities";
import { SourceBadge } from "@/components/public/SourceBadge";

type CardOptions = {
  hideLogo?: boolean;
  hideFooter?: boolean;
  inert?: boolean;
  isCarousel?: boolean;
  className?: string;
};

function LogoMark({ item }: { item: OpportunityDoc }) {
  // `logo` may be a real image URL (event thumbnail / company logo) or short
  // initials text; only treat an actual URL/asset path as an image.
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
      <div className="t-card-logo fallback">
        <span>{label}</span>
      </div>
    );
  }
  return (
    <div className="t-card-logo">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img
        src={direct}
        alt=""
        loading="lazy"
        decoding="async"
        referrerPolicy="no-referrer"
        onError={() => setFailed(true)}
      />
      <span>{label}</span>
    </div>
  );
}

export function OpportunityCard({
  item,
  options = {},
}: {
  item: OpportunityDoc;
  options?: CardOptions;
}) {
  const tag = item.tag || item.category || "Opportunity";
  const title = item.title || "Untitled Opportunity";
  const mode = item.mode || item.meta || "Remote";
  const reward = getListedReward(item);
  const website = normalizeUrl(item.website || item.officialUrl) || "#";
  const hosted = item.sourceType === "campus_event" || item.hostedByNexora === true;

  const handleClick = () => {
    if (options.inert) return;
    if (options.isCarousel) {
      window.location.href = "/register";
    } else {
      window.open(website, "_blank", "noopener,noreferrer");
    }
  };

  return (
    <div
      className={`t-card${options.className ? ` ${options.className}` : ""}`}
      style={{ cursor: options.inert ? "default" : "pointer" }}
      onClick={handleClick}
    >
      {options.hideLogo ? (
        <div className="t-tag" style={{ marginBottom: 16 }}>
          {tag.toUpperCase()}
        </div>
      ) : (
        <div
          style={{
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center",
            marginBottom: 16,
          }}
        >
          <LogoMark item={item} />
          <div className="t-tag" style={{ marginBottom: 0 }}>
            {hosted ? "REGISTER ON NEXORA" : tag.toUpperCase()}
          </div>
        </div>
      )}

      <h3>{title}</h3>
      <p className="t-card-desc">{item.focus || item.subtitle || ""}</p>
      <div className="t-meta">
        <span>
          <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z" />
            <circle cx="12" cy="10" r="3" />
          </svg>
          {mode}
        </span>
        <span>
          <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
            <line x1="16" y1="2" x2="16" y2="6" />
            <line x1="8" y1="2" x2="8" y2="6" />
            <line x1="3" y1="10" x2="21" y2="10" />
          </svg>
          {formatDeadline(item.deadline)}
        </span>
        <SourceBadge source={item.source} />
      </div>

      {!options.hideFooter && (
        <div className="t-footer">
          <div>
            <div className="t-footer-label">{reward.label}</div>
            <div className="t-footer-value">{reward.value}</div>
          </div>
          <svg className="t-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <path d="M9 18l6-6-6-6" />
          </svg>
        </div>
      )}
    </div>
  );
}
