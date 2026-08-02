"use client";

// Ported from dashboard.html. Static widget structure preserved verbatim; the
// greeting, quick-action navigation, featured feed, tracker counts, and matched
// list are wired to live Firestore data.
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth-context";
import { useOpportunities, matchScore, opportunityUrl } from "@/lib/hooks/useOpportunities";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { computeTrackerCounts } from "@/lib/dashboard/tracker";
import { FeaturedCard } from "@/components/dashboard/FeaturedCard";
import { OpportunityLogo } from "@/components/dashboard/OpportunityLogo";

function greetingPrefix() {
  const h = new Date().getHours();
  if (h < 12) return "Good morning";
  if (h < 18) return "Good afternoon";
  return "Good evening";
}

// A small SVG glyph set for the Next Actions list.
const ACTION_ICONS: Record<string, React.ReactNode> = {
  profile: <><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" /><circle cx="12" cy="7" r="4" /></>,
  saved: <><path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" /></>,
  project: <><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" /></>,
  link: <><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71" /><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71" /></>,
  done: <><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" /><polyline points="22 4 12 14.01 9 11.01" /></>,
};

type NextAction = { id: string; icon: string; color: string; title: string; sub: string; href: string };

export default function DashboardHome() {
  const router = useRouter();
  const { user } = useAuth();
  const { data: opportunities = [], isLoading } = useOpportunities();
  const { saved, applications, profile } = useDashboardData();
  const counts = computeTrackerCounts(saved.length, applications);
  const featured = opportunities.slice(0, 4);
  const matched = opportunities.slice(4, 8);
  const firstName = user?.displayName?.split(" ")[0] || "Builder";

  const go = (href: string) => router.push(href);
  const openOpportunity = (item: (typeof opportunities)[number]) => {
    const url = opportunityUrl(item);
    if (url) window.open(url, "_blank", "noopener,noreferrer");
    else go("/discover");
  };

  // Build "Today's Next Actions" from live profile + tracker data (max 4).
  const p = (profile ?? {}) as Record<string, unknown>;
  const arr = (k: string) => (Array.isArray(p[k]) ? (p[k] as unknown[]) : []);
  const skills = arr("skills");
  const projects = arr("projects");
  const savedToApply = saved.length;
  const nextActions: NextAction[] = [];
  if (!p.headline || skills.length === 0)
    nextActions.push({ id: "profile", icon: "profile", color: "icon-purple", title: "Complete your profile", sub: "Add a headline, skills & experience", href: "/my-profile" });
  if (projects.length === 0)
    nextActions.push({ id: "project", icon: "project", color: "icon-blue", title: "Add your first project", sub: "Turn your work into visible proof", href: "/my-profile" });
  const nextCampusEvent = applications
    .filter((item) => item.source === "campus_event" && item.status !== "Completed")
    .sort((a, b) => Date.parse(a.deadline || "") - Date.parse(b.deadline || ""))[0];
  if (nextCampusEvent)
    nextActions.unshift({ id: `event-${nextCampusEvent.id}`, icon: "saved", color: "icon-purple", title: nextCampusEvent.title || "Upcoming campus event", sub: `${nextCampusEvent.eventStatus || nextCampusEvent.status || "Registered"} · Check the next deadline`, href: "/track" });
  if (savedToApply > 0)
    nextActions.push({ id: "saved", icon: "saved", color: "icon-green", title: `Apply to ${savedToApply} saved ${savedToApply === 1 ? "opportunity" : "opportunities"}`, sub: "Move them forward in your tracker", href: "/track" });
  if (!p.githubUrl || !p.linkedinUrl)
    nextActions.push({ id: "link", icon: "link", color: "icon-orange", title: "Connect GitHub & LinkedIn", sub: "Build trust on your public profile", href: "/settings" });

  return (
    <div className="dashboard-scroll">
      <section className="hero-section">
        <div className="greeting">
          <h1 id="profile-greeting">
            {greetingPrefix()}, {firstName}
          </h1>
          <p>
            Discover opportunities, <strong>build</strong> projects, track progress, and grow your
            future.
          </p>
        </div>
        <div className="quick-actions-grid">
          <div className="quick-card" role="button" tabIndex={0} onClick={() => go("/discover")}>
            <div className="qc-icon icon-purple">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="12" cy="12" r="10" />
                <line x1="2" y1="12" x2="22" y2="12" />
                <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z" />
              </svg>
            </div>
            <div className="qc-text">
              <h3>Explore Opportunities</h3>
              <p>Find internships, hackathons &amp; more</p>
            </div>
            <svg className="qc-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <polyline points="9 18 15 12 9 6" />
            </svg>
          </div>
          <div className="quick-card" role="button" tabIndex={0} onClick={() => go("/freelance")}>
            <div className="qc-icon icon-blue">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <line x1="22" y1="2" x2="11" y2="13" />
                <polygon points="22 2 15 22 11 13 2 9 22 2" />
              </svg>
            </div>
            <div className="qc-text">
              <h3>Post a Gig</h3>
              <p>Share paid work with builders</p>
            </div>
            <svg className="qc-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <polyline points="9 18 15 12 9 6" />
            </svg>
          </div>
          <div className="quick-card" role="button" tabIndex={0} onClick={() => go("/freelance")}>
            <div className="qc-icon icon-green">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <rect x="2" y="7" width="20" height="14" rx="2" ry="2" />
                <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16" />
              </svg>
            </div>
            <div className="qc-text">
              <h3>Create Service Pack</h3>
              <p>Offer your skills as services</p>
            </div>
            <svg className="qc-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <polyline points="9 18 15 12 9 6" />
            </svg>
          </div>
          <div className="quick-card" role="button" tabIndex={0} onClick={() => go("/my-profile")}>
            <span className="badge-new-floating">New</span>
            <div className="qc-icon icon-blue-light">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" />
              </svg>
            </div>
            <div className="qc-text">
              <h3>My Projects</h3>
              <p>Build &amp; showcase your work</p>
            </div>
            <svg className="qc-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <polyline points="9 18 15 12 9 6" />
            </svg>
          </div>
        </div>
      </section>

      <div className="widget-grid">
        <div className="col-main">
          <div className="widget-panel">
            <div className="widget-header">
              <h2>Featured Opportunities</h2>
              <div className="widget-actions">
                <a onClick={() => go("/discover")} style={{ cursor: "pointer" }}>
                  View all
                </a>
              </div>
            </div>
            <div
              className="featured-cards"
              id="opportunity-feed"
              style={isLoading || featured.length === 0 ? { minHeight: 374, display: "flex", alignItems: "center", justifyContent: "center" } : undefined}
            >
              {isLoading ? (
                <div className="empty-state">Loading opportunities…</div>
              ) : featured.length === 0 ? (
                <div className="empty-state">No opportunities yet.</div>
              ) : (
                featured.map((item) => <FeaturedCard key={item.id} item={item} />)
              )}
            </div>
          </div>

          <div className="widget-panel">
            <div className="widget-header">
              <h2>Tracker Summary</h2>
              <a onClick={() => go("/track")} style={{ cursor: "pointer" }}>
                View all
              </a>
            </div>
            <div className="tracker-layout">
              <div className="tracker-stats">
                {[
                  { label: "Saved", icon: "icon-purple", id: "saved" },
                  { label: "Applied", icon: "icon-blue", id: "applied" },
                  { label: "Submitted", icon: "icon-orange", id: "submitted" },
                  { label: "Interview", icon: "icon-orange", id: "interview" },
                  { label: "Offer", icon: "icon-green", id: "offer" },
                  { label: "Rejected", icon: "icon-red", id: "rejected" },
                  { label: "Completed", icon: "icon-green", id: "completed" },
                ].map((s) => (
                  <div className="stat-box" key={s.id}>
                    <div className="stat-head">
                      <span className={`stat-icon ${s.icon}`} />
                      {s.label}
                    </div>
                    <div className="stat-value" id={`tracker-${s.id}-count`}>
                      {counts[(s.label as keyof typeof counts)] ?? 0}
                    </div>
                    <div className={`stat-bar bg-${s.icon.replace("icon-", "")}`} style={{ width: "100%" }} />
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>

        <div className="col-side">
          <div className="widget-panel">
            <div className="widget-header">
              <h2>Today&apos;s Next Actions</h2>
              <a onClick={() => go("/track")} style={{ cursor: "pointer" }}>
                View all
              </a>
            </div>
            <ul className="action-list" id="profile-actions-list">
              {nextActions.length === 0 ? (
                <li className="action-empty">
                  <div className="action-icon icon-green">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">{ACTION_ICONS.done}</svg>
                  </div>
                  <div className="action-text">
                    <h4>You&apos;re all caught up 🎉</h4>
                    <p>Explore new opportunities to keep momentum</p>
                  </div>
                </li>
              ) : (
                nextActions.map((a) => (
                  <li key={a.id} className="action-item" role="button" tabIndex={0} onClick={() => go(a.href)}>
                    <div className={`action-icon ${a.color}`}>
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">{ACTION_ICONS[a.icon]}</svg>
                    </div>
                    <div className="action-text">
                      <h4>{a.title}</h4>
                      <p>{a.sub}</p>
                    </div>
                    <svg className="action-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <polyline points="9 18 15 12 9 6" />
                    </svg>
                  </li>
                ))
              )}
            </ul>
          </div>

          <div className="widget-panel">
            <div className="widget-header">
              <h2>Matched for You</h2>
              <a onClick={() => go("/discover")} style={{ cursor: "pointer" }}>
                View all
              </a>
            </div>
            <ul
              className="match-list"
              id="profile-matched-list"
              style={isLoading || matched.length === 0 ? { minHeight: 120, display: "flex", alignItems: "center", justifyContent: "center" } : undefined}
            >
              {isLoading ? (
                <div style={{ opacity: 0.5, fontSize: 13 }}>Loading matches...</div>
              ) : matched.length === 0 ? (
                <div style={{ opacity: 0.5, fontSize: 13 }}>No matches yet.</div>
              ) : (
                matched.map((item) => (
                  <li
                    key={item.id}
                    className="match-item"
                    role="button"
                    tabIndex={0}
                    onClick={() => openOpportunity(item)}
                    title={opportunityUrl(item) ? "Open opportunity website" : "Discover"}
                  >
                    <OpportunityLogo item={item} wrapClass="match-logo" />
                    <div className="match-text">
                      <h4>{item.title}</h4>
                      <p>{item.subtitle || item.tag || item.category || "Opportunity"}</p>
                    </div>
                    <span className="match-score">{matchScore(item.title)}%</span>
                  </li>
                ))
              )}
            </ul>
            <a onClick={() => go("/discover")} className="explore-more" style={{ cursor: "pointer" }}>
              Explore more opportunities &rarr;
            </a>
          </div>
        </div>
      </div>

      <div className="footer-banner">
        <div className="banner-icon">🌐</div>
        <div className="banner-text">
          <h3>Showcase your work to the world</h3>
          <p>
            Keep your profile updated and share one credible link to your work,
            collaborators and clients.
          </p>
        </div>
        <button className="ui-btn ui-btn--secondary" type="button" onClick={() => go("/my-profile")}>
          Go to Public Profile &rarr;
        </button>
      </div>
    </div>
  );
}
