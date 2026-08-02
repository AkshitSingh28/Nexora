"use client";

// In-app opportunity detail view, ported from the #discover-detail-view section
// of discover.html (banner + info strip + eligibility/benefits/links + sticky
// actions). Reachable from a card's "View Details".
import { useAuth } from "@/lib/auth-context";
import { initials, normalizeUrl, websiteLogoUrl, type OpportunityDoc } from "@/lib/hooks/useOpportunities";
import { classifyOpportunity } from "@/lib/dashboard/classify";
import { addApplication, saveOpportunity } from "@/lib/dashboard/mutations";
import { useDialog } from "@/components/dashboard/DialogProvider";

export function DiscoverDetail({ item, onBack }: { item: OpportunityDoc; onBack: () => void }) {
  const { user } = useAuth();
  const { toast } = useDialog();
  const status = classifyOpportunity(item);
  const website = normalizeUrl(item.website || item.officialUrl);
  const logo = websiteLogoUrl(item.website || item.officialUrl);
  const hosted = item.sourceType === "campus_event" || item.hostedByNexora === true;
  let h = 0;
  for (const ch of item.title || "") h = (h * 31 + ch.charCodeAt(0)) | 0;
  const match = 85 + (Math.abs(h) % 11);

  const strip = [
    ["Deadline", status.sublabel.replace("Deadline: ", "") || "Apply anytime"],
    ["Mode", (item.mode as string) || "Online"],
    ["Category", (item.tag || item.category || "Opportunity") as string],
    ["Location", (item.location as string) || "—"],
    ["Match Score", `${match}% Match`],
  ];

  return (
    <div className="detail-view-container">
      <button className="btn-back-breadcrumb" onClick={onBack}>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <polyline points="15 18 9 12 15 6" />
        </svg>
        Back to Discover
      </button>

      <div className="detail-banner">
        <div className="detail-banner-left">
          <div className="detail-logo-box">
            {logo ? (
              /* eslint-disable-next-line @next/next/no-img-element */
              <img src={logo} alt="" style={{ width: "100%", height: "100%", objectFit: "contain" }} referrerPolicy="no-referrer" />
            ) : (
              initials(item.title)
            )}
          </div>
          <div className="detail-banner-info">
            <h2>{item.title}</h2>
            <p>
              Organised by <span style={{ fontWeight: 600, color: "white" }}>{item.subtitle || "Nexora Team"}</span>{hosted ? " · Registration on Nexora" : ""}
            </p>
          </div>
        </div>
      </div>

      <div className="detail-info-strip">
        {strip.map(([label, val]) => (
          <div className="detail-strip-item" key={label}>
            <span className="detail-strip-label">{label}</span>
            <span className="detail-strip-val" style={label === "Match Score" ? { color: "var(--success-green)" } : undefined}>{val}</span>
          </div>
        ))}
      </div>

      <div className="detail-columns-grid">
        <div className="detail-card">
          <h3>Eligibility Criteria</h3>
          <ul className="detail-list">
            <li className="detail-list-item">{(item.eligibility as string) || "Open to students and builders"}</li>
            <li className="detail-list-item">Verify requirements on the official listing</li>
          </ul>
        </div>
        <div className="detail-card">
          <h3>What you get</h3>
          <ul className="detail-list">
            {item.focus ? (
              <li className="detail-list-item">{item.focus}</li>
            ) : (
              <li className="detail-list-item" style={{ color: "var(--text-muted)" }}>
                Details on the official listing
              </li>
            )}
            <li className="detail-list-item">{hosted ? "Registration is added to Track automatically" : "Trackable in Nexora once saved"}</li>
          </ul>
        </div>
        <div className="detail-card">
          <h3>Important Links</h3>
          <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
            {website ? (
              <a href={website} target="_blank" rel="noopener noreferrer" className="link-list-item">Official Website ↗</a>
            ) : (
              <span style={{ color: "var(--text-muted)", fontSize: 13 }}>No official link provided</span>
            )}
          </div>
        </div>
      </div>

      <div className="detail-sticky-bar">
        <div id="detail-focus-text" style={{ fontSize: 13.5, color: "var(--text-body)", maxWidth: "60%" }}>
          {item.focus || "Solve real problems and create impact with your ideas."}
        </div>
        <div style={{ display: "flex", gap: 12 }}>
          {!hosted && <button
            className="ui-btn ui-btn--secondary"
            onClick={() => { if (!user) return toast("Sign in to save."); saveOpportunity(user.uid, item.id, { title: item.title, category: item.tag || item.category, website }); toast("Saved."); }}
          >
            Save Opportunity
          </button>}
          {!hosted && <button
            className="ui-btn ui-btn--secondary"
            onClick={() => { if (!user) return toast("Sign in to track."); addApplication(user.uid, item.id, { title: item.title, category: item.tag || item.category, status: "Saved", deadline: item.deadline || "" }); toast("Added to tracker."); }}
          >
            Add to Tracker
          </button>}
          {website && (
            <a href={website} target={hosted ? undefined : "_blank"} rel={hosted ? undefined : "noopener noreferrer"} className="ui-btn ui-btn--primary">
              {hosted ? "Register on Nexora →" : "Open Official Website ↗"}
            </a>
          )}
        </div>
      </div>
    </div>
  );
}
