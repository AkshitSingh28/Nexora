"use client";

// Faithful port of renderDiscoverCard() from v2-dashboard.js — the exact
// .opp-card structure discover.css styles (white card, favicon logo, urgency
// badges, match score, action buttons).
import { useAuth } from "@/lib/auth-context";
import {
  matchScore,
  opportunityUrl,
  type OpportunityDoc,
} from "@/lib/hooks/useOpportunities";
import { OpportunityLogo } from "@/components/dashboard/OpportunityLogo";
import { classifyOpportunity } from "@/lib/dashboard/classify";
import { addApplication, saveOpportunity } from "@/lib/dashboard/mutations";

export function DiscoverCard({
  item,
  saved,
  onViewDetails,
}: {
  item: OpportunityDoc;
  saved: boolean;
  onViewDetails?: (item: OpportunityDoc) => void;
}) {
  const { user } = useAuth();
  const status = classifyOpportunity(item);
  const score = matchScore(item.title);
  const portalUrl = opportunityUrl(item);
  const hosted = item.sourceType === "campus_event" || item.hostedByNexora === true;

  // Whole-tile click: open the opportunity website; if none, fall back to the
  // in-app detail view so the tile always does something. Buttons stopPropagation.
  const onTileClick = () => {
    if (portalUrl && hosted) window.location.href = portalUrl;
    else if (portalUrl) window.open(portalUrl, "_blank", "noopener,noreferrer");
    else onViewDetails?.(item);
  };
  const stop = (fn: () => void) => (e: React.MouseEvent) => {
    e.stopPropagation();
    fn();
  };

  return (
    <div
      className="opp-card opp-card-clickable"
      role="link"
      tabIndex={0}
      onClick={onTileClick}
      onKeyDown={(e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          onTileClick();
        }
      }}
      title={portalUrl ? "Open opportunity website" : "View details"}
    >
      <div className="opp-card-main">
        <OpportunityLogo item={item} />
        <div className="opp-card-info">
          <h3 className="opp-card-title">{item.title || "Untitled"}</h3>
          <div className="opp-card-organizer">{item.subtitle || "Nexora Team"}</div>
          <div className="opp-tags-row">
            <span className="opp-tag">{item.tag || item.category}</span>
            {hosted && <span className="opp-tag" style={{ background: "rgba(43,127,255,.1)", color: "var(--primary-blue)" }}>Registration on Nexora</span>}
            {item.mode && (
              <span className="opp-tag" style={{ background: "rgba(30, 93, 250, 0.05)", color: "var(--primary-blue)" }}>
                {item.mode}
              </span>
            )}
            {(item.eligibility as string) && (
              <span className="opp-tag" style={{ background: "rgba(16, 185, 129, 0.05)", color: "var(--success-green)" }}>
                {item.eligibility as string}
              </span>
            )}
          </div>
          <p className="opp-card-desc">{item.focus}</p>
        </div>
      </div>

      <div className="opp-urgency-info">
        <span className={`opp-urgency-days ${status.badgeClass}`}>{status.label}</span>
        <span className="opp-urgency-date">{status.sublabel}</span>
      </div>

      <div className="opp-card-right">
        <div className="opp-match-badge">{score}% Match</div>
        <div className="opp-card-actions">
          <button className="opp-btn opp-btn-secondary btn-details-card" onClick={stop(() => onViewDetails?.(item))}>
            View Details
          </button>
          <button
            className="opp-btn opp-btn-outline"
            title={saved ? "Saved" : "Save"}
            onClick={stop(() => { if (user) saveOpportunity(user.uid, item.id, { title: item.title, category: item.tag || item.category, website: portalUrl }); })}
          >
            <svg width="14" height="14" viewBox="0 0 24 24" fill={saved ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2">
              <path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" />
            </svg>{" "}
            Save
          </button>
          {hosted && portalUrl ? (
            <a className="opp-btn opp-btn-primary" href={portalUrl} onClick={(e) => e.stopPropagation()}>
              Register on Nexora &rarr;
            </a>
          ) : status.kind === "platform" && portalUrl ? (
            <a className="opp-btn opp-btn-primary" href={portalUrl} target="_blank" rel="noopener noreferrer" onClick={(e) => e.stopPropagation()}>
              Explore opportunities &rarr;
            </a>
          ) : (
            <button
              className="opp-btn opp-btn-primary"
              title="Add to Tracker"
              onClick={stop(() => { if (user) addApplication(user.uid, item.id, { title: item.title, category: item.tag || item.category, status: "Saved", deadline: item.deadline || "" }); })}
            >
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5">
                <path d="M12 5v14M5 12h14" />
              </svg>{" "}
              Add to Tracker
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
