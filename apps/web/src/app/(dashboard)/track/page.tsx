"use client";

// Verbatim port of track.html (tracker-mode-card, status cards with per-stage
// icons, priority actions, applications table) wired to live Firestore via the
// canonical TRACK_STAGES taxonomy.
import "@/styles/track.css";
import { useMemo, useState } from "react";
import Link from "next/link";
import { useAuth } from "@/lib/auth-context";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { useDialog } from "@/components/dashboard/DialogProvider";
import { computeTrackerCounts, normalizeStage, TRACK_STAGES } from "@/lib/dashboard/tracker";
import { createApplication, createNotification, deleteApplication, updateApplicationStatus } from "@/lib/dashboard/mutations";
import { normalizeUrl } from "@/lib/hooks/useOpportunities";

const PER_PAGE = 8;

const STATUS_CARDS = [
  { stage: "Saved", cls: "bg-purple-10 text-purple", icon: <><path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" /></> },
  { stage: "Applied", cls: "bg-blue-10 text-blue", icon: <><line x1="22" y1="2" x2="11" y2="13" /><polygon points="22 2 15 22 11 13 2 9 22 2" /></> },
  { stage: "Submitted", cls: "bg-orange-10 text-orange", icon: <><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" /><polyline points="14 2 14 8 20 8" /><line x1="16" y1="13" x2="8" y2="13" /><line x1="16" y1="17" x2="8" y2="17" /></> },
  { stage: "Interview", cls: "bg-purple-10 text-purple", icon: <><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" /><circle cx="9" cy="7" r="4" /><path d="M23 21v-2a4 4 0 0 0-3-3.87" /><path d="M16 3.13a4 4 0 0 1 0 7.75" /></> },
  { stage: "Offer", cls: "bg-green-10 text-green", icon: <><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" /></> },
  { stage: "Rejected", cls: "bg-red-10 text-red", icon: <><circle cx="12" cy="12" r="10" /><line x1="15" y1="9" x2="9" y2="15" /><line x1="9" y1="9" x2="15" y2="15" /></> },
  { stage: "Completed", cls: "bg-green-10 text-green", icon: <><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" /><polyline points="22 4 12 14.01 9 11.01" /></> },
] as const;

const TABS = ["All", "Events", "Opportunities", "Freelance Work", "Competitions", "Internships", "Research", "Volunteer"];

type PriorityCard = { tag: string; cls: string; iconCls: string; title: string; sub: string };

// Real priority list computed from the user's tracker — interviews first, then
// deadline-driven items, then saved-but-not-applied nudges. Replaces the old
// hardcoded demo cards.
function computePriorityCards(
  applications: { id: string; title?: string; category?: string; status?: string; deadline?: string }[],
  savedCount: number,
): PriorityCard[] {
  const cards: PriorityCard[] = [];
  const now = Date.now();

  const withStage = applications.map((a) => ({ app: a, stage: normalizeStage(a.status) }));

  for (const { app, stage } of withStage) {
    if (stage === "Interview") {
      cards.push({
        tag: "Interview",
        cls: "text-purple bg-purple-10",
        iconCls: "bg-purple-10 text-purple",
        title: `Prepare for ${app.title || "your"} interview`,
        sub: app.category || "Opportunity",
      });
    }
  }

  const dated = withStage
    .filter(({ stage }) => stage === "Saved" || stage === "Applied" || stage === "Submitted")
    .map(({ app }) => ({ app, ts: Date.parse(app.deadline || "") }))
    .filter(({ ts }) => Number.isFinite(ts) && ts >= now - 86400000)
    .sort((a, b) => a.ts - b.ts);

  for (const { app, ts } of dated) {
    const days = Math.max(0, Math.ceil((ts - now) / 86400000));
    const urgent = days <= 3;
    cards.push({
      tag: days === 0 ? "Due today" : `${days} day${days === 1 ? "" : "s"} left`,
      cls: urgent ? "text-red bg-red-10" : "text-orange bg-orange-10",
      iconCls: urgent ? "bg-red-10 text-red" : "bg-orange-10 text-orange",
      title: `${normalizeStage(app.status) === "Saved" ? "Apply to" : "Follow up on"} ${app.title || "tracked application"}`,
      sub: app.category || "Opportunity",
    });
  }

  const savedStageCount = withStage.filter(({ stage }) => stage === "Saved").length + savedCount;
  if (savedStageCount > 0) {
    cards.push({
      tag: "Next step",
      cls: "text-green bg-green-10",
      iconCls: "bg-green-10 text-green",
      title: `Apply to ${savedStageCount} saved opportunit${savedStageCount === 1 ? "y" : "ies"}`,
      sub: "Saved",
    });
  }

  return cards.slice(0, 5);
}

export default function TrackPage() {
  const { user } = useAuth();
  const { saved, applications, loading } = useDashboardData();
  const { dialog, toast } = useDialog();
  const [tab, setTab] = useState("All");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(1);

  const counts = useMemo(() => computeTrackerCounts(saved.length, applications), [saved.length, applications]);
  const priorityCards = useMemo(
    () => computePriorityCards(applications, saved.length),
    [applications, saved.length],
  );
  const filtered = useMemo(() => {
    const q = search.toLowerCase();
    return applications.filter((a) => {
      const catMatch = tab === "All" || (tab === "Events" ? a.source === "campus_event" || (a.category || "").toLowerCase() === "event" : (a.category || "").toLowerCase().includes(tab.toLowerCase().replace(" work", "")));
      const searchMatch = !q || `${a.title} ${a.organizer} ${a.category}`.toLowerCase().includes(q);
      return catMatch && searchMatch;
    });
  }, [applications, tab, search]);
  const totalPages = Math.max(1, Math.ceil(filtered.length / PER_PAGE));
  const rows = filtered.slice((page - 1) * PER_PAGE, page * PER_PAGE);

  const addApplication = async () => {
    const r = await dialog({
      title: "Track a new opportunity",
      message: "Add the key details and Nexora will place it in your application tracker.",
      confirmText: "Save to tracker",
      fields: [
        { name: "title", label: "Role or event", placeholder: "Frontend Developer Intern", required: true },
        { name: "organizer", label: "Company or organizer", placeholder: "Google, MLH, college club" },
        { name: "status", label: "Stage", placeholder: "Saved, Applied, Interview, Offer" },
        { name: "deadline", label: "Deadline", placeholder: "2026-07-15 or TBA" },
        { name: "website", label: "Official link", type: "url", placeholder: "https://example.com/apply" },
        { name: "notes", label: "Notes", placeholder: "Resume needed, next step..." },
      ],
    });
    if (!r.confirmed) return;
    const title = (r.values.title || "").trim().slice(0, 140);
    if (!title) return toast("Add the role or opportunity name before saving.");
    if (!user) return toast("Sign in to save to your tracker.");
    await createApplication(user.uid, {
      title,
      organizer: (r.values.organizer || "Organizer").slice(0, 160),
      category: "Opportunity",
      status: (r.values.status || "Saved").slice(0, 40),
      deadline: (r.values.deadline || "TBA").slice(0, 120),
      website: r.values.website ? normalizeUrl(r.values.website) : "",
      notes: (r.values.notes || "").slice(0, 500),
    });
    await createNotification(user.uid, "Application saved", `${title} was added to your tracker.`, { type: "Applications", targetType: "application" });
    toast("Application added to tracker.");
  };

  return (
    <div className="dashboard-scroll">
      {/* Tracker mode */}
      <div className="tracker-mode-card">
        <div className="tm-left">
          <div className="tm-icon bg-purple-10 text-purple">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <ellipse cx="12" cy="5" rx="9" ry="3" />
              <path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3" />
              <path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5" />
            </svg>
          </div>
          <div className="tm-text">
            <h3>Tracker Mode: Manual</h3>
            <p>
              You are using manual tracking on the web dashboard.
              <br />
              App-only Auto Tracker is managed in the Nexora mobile app.
            </p>
            <Link href="/settings#settings-tracker" className="text-purple link-arrow">
              Learn more about tracker modes &rarr;
            </Link>
          </div>
        </div>
        <div className="tm-right">
          <button className="ui-btn ui-btn--primary" type="button" onClick={addApplication}>
            + Add Application
          </button>
        </div>
      </div>

      {/* Status cards */}
      <div className="status-cards-row">
        {STATUS_CARDS.map((s) => (
          <div className="status-card" key={s.stage}>
            <div className={`sc-icon ${s.cls}`}>
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                {s.icon}
              </svg>
            </div>
            <div className="sc-info">
              <span>{s.stage}</span>
              <strong id={`track-count-${s.stage.toLowerCase()}`}>{counts[s.stage]}</strong>
            </div>
          </div>
        ))}
      </div>

      {/* Priority actions */}
      <div className="priority-actions-section">
        <div className="section-header">
          <div className="sh-title">
            <svg className="text-purple" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" />
            </svg>
            <h2>Priority Actions</h2>
          </div>
          <Link href="/notifications" className="text-purple">
            View All Actions &rarr;
          </Link>
        </div>
        <div className="priority-cards-scroll">
          {priorityCards.length === 0 ? (
            <div className="empty-state">
              {loading ? "Loading your tracker…" : "All caught up — nothing needs action right now."}
            </div>
          ) : (
            priorityCards.map((p) => (
              <div className="priority-card" key={p.title}>
                <div className={`pc-icon ${p.iconCls}`}>
                  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <circle cx="12" cy="12" r="10" />
                    <polyline points="12 6 12 12 16 14" />
                  </svg>
                </div>
                <div className="pc-content">
                  <span className={`pc-tag ${p.cls}`}>{p.tag}</span>
                  <h4>{p.title}</h4>
                  <p>{p.sub}</p>
                </div>
              </div>
            ))
          )}
        </div>
      </div>

      {/* Applications table */}
      <div className="table-widget">
        <div className="table-tabs">
          <div className="tabs-list" id="track-tabs-list">
            {TABS.map((t) => (
              <button key={t} className={`tab${tab === t ? " active" : ""}`} onClick={() => { setTab(t); setPage(1); }}>
                {t}
              </button>
            ))}
          </div>
          <input
            type="text"
            className="search-input"
            placeholder="Search tracker…"
            value={search}
            onChange={(e) => { setSearch(e.target.value); setPage(1); }}
            style={{ maxWidth: 220, height: 36, borderRadius: 8, border: "1px solid var(--border-color)", padding: "0 12px", fontSize: 13 }}
          />
        </div>
        <div className="table-container" style={{ overflowX: "auto", width: "100%" }}>
          <table className="data-table">
            <thead>
              <tr>
                <th>Opportunity / Work</th>
                <th>Type</th>
                <th>Stage</th>
                <th>Deadline</th>
                <th>Next Action</th>
                <th>Action</th>
              </tr>
            </thead>
            <tbody id="track-applications-table-body">
              {rows.length === 0 ? (
                <tr>
                  <td colSpan={6}>
                    <div className="empty-state">
                      {loading ? "Loading your applications…" : "No applications in your tracker yet."}
                    </div>
                  </td>
                </tr>
              ) : (
                rows.map((a) => (
                  <tr key={a.id}>
                    <td>{a.title || "Tracked application"}</td>
                    <td>{a.category || "Opportunity"}</td>
                    <td>
                      {a.source === "campus_event" || a.lockedBySystem ? <span className="stage-select" style={{ display: "inline-flex", cursor: "default" }}>{a.eventStatus || a.status || "Registered"}</span> : <select
                        className="stage-select"
                        defaultValue={normalizeStage(a.status)}
                        onChange={(e) => user && updateApplicationStatus(user.uid, a.id, e.target.value)}
                      >
                        {TRACK_STAGES.map((st) => (
                          <option key={st} value={st}>{st}</option>
                        ))}
                      </select>}
                    </td>
                    <td>{a.deadline || "—"}</td>
                    <td>{a.notes || "Verify next step"}</td>
                    <td>
                      {a.source === "campus_event" || a.lockedBySystem ? <a className="ui-btn ui-btn--secondary ui-btn--sm" href={String(a.website || "#")}>View event</a> : <button className="ui-btn ui-btn--secondary ui-btn--sm" onClick={() => user && deleteApplication(user.uid, a.id)}>Delete</button>}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
        <div className="pagination-footer">
          <p id="track-table-showing-entries">
            Showing {rows.length} of {filtered.length} entries
          </p>
          <div className="page-controls" id="track-table-pagination-controls" style={{ display: "flex", gap: 8, alignItems: "center" }}>
            <button className="ui-btn ui-btn--ghost ui-btn--sm" disabled={page <= 1} onClick={() => setPage((p) => Math.max(1, p - 1))}>Prev</button>
            <span style={{ fontSize: 13, color: "var(--text-body)" }}>Page {page} of {totalPages}</span>
            <button className="ui-btn ui-btn--ghost ui-btn--sm" disabled={page >= totalPages} onClick={() => setPage((p) => Math.min(totalPages, p + 1))}>Next</button>
          </div>
        </div>
      </div>
    </div>
  );
}
