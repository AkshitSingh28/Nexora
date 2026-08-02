"use client";

// Featured-opportunity card for the dashboard home, ported from
// renderOpportunityCard() in v2-dashboard.js (dark gradient style variants).
import { useAuth } from "@/lib/auth-context";
import { opportunityUrl, type OpportunityDoc } from "@/lib/hooks/useOpportunities";
import { OpportunityLogo } from "@/components/dashboard/OpportunityLogo";
import { addApplication, saveOpportunity } from "@/lib/dashboard/mutations";

const STYLES = ["style-dark-blue", "style-black", "style-deep-blue", "style-gradient"];

function styleFor(id: string) {
  let h = 0;
  for (let i = 0; i < id.length; i++) h = ((h << 5) - h + id.charCodeAt(i)) | 0;
  return STYLES[Math.abs(h) % STYLES.length];
}

export function FeaturedCard({ item }: { item: OpportunityDoc }) {
  const { user } = useAuth();
  const website = opportunityUrl(item);
  const stop = (fn: () => void) => (e: React.MouseEvent) => {
    e.stopPropagation();
    fn();
  };
  return (
    <div
      className={`opp-card ${styleFor(item.id)}${website ? " opp-card-clickable" : ""}`}
      role={website ? "link" : undefined}
      tabIndex={website ? 0 : undefined}
      onClick={website ? () => window.open(website, "_blank", "noopener,noreferrer") : undefined}
      onKeyDown={website ? (e) => { if (e.key === "Enter") window.open(website, "_blank", "noopener,noreferrer"); } : undefined}
      title={website ? "Open opportunity website" : undefined}
    >
      <OpportunityLogo item={item} wrapClass="opp-card-logo" />
      <h3>{item.title}</h3>
      <p className="opp-subtitle">{item.subtitle || item.tag}</p>
      <div className="opp-tags">
        <span className="tag bg-white-10">{item.tag || item.category}</span>
        {item.mode && <span className="tag bg-orange-10 text-orange">{item.mode}</span>}
      </div>
      <p className="opp-desc">{item.focus}</p>
      <div className="opp-card-footer">
        <button
          className="icon-btn"
          title="Save"
          onClick={stop(() => { if (user) saveOpportunity(user.uid, item.id, { title: item.title, category: item.tag || item.category, website }); })}
        >
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" />
          </svg>
        </button>
        <button
          className="circle-btn"
          title="Track"
          onClick={stop(() => { if (user) addApplication(user.uid, item.id, { title: item.title, category: item.tag || item.category, status: "Saved" }); })}
        >
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <line x1="5" y1="12" x2="19" y2="12" />
            <polyline points="12 5 19 12 12 19" />
          </svg>
        </button>
        {website && (
          <a href={website} target="_blank" rel="noopener noreferrer" onClick={(e) => e.stopPropagation()} style={{ marginLeft: 8, color: "white", textDecoration: "none", fontSize: 13 }}>
            Apply &rarr;
          </a>
        )}
      </div>
    </div>
  );
}
