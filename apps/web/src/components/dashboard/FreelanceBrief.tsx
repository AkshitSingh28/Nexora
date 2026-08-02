"use client";

// Freelance Work Brief detail view, ported from renderWorkBrief() + the
// #view-work-brief section of freelance.html (stats, skills, deliverables,
// milestones, apply).
import { useAuth } from "@/lib/auth-context";
import { useDialog } from "@/components/dashboard/DialogProvider";
import { createApplication } from "@/lib/dashboard/mutations";
import { normalizeUrl } from "@/lib/hooks/useOpportunities";
import type { FreelanceJob } from "@/lib/hooks/useFreelanceJobs";

function initials(v?: string) {
  return String(v || "NX").slice(0, 2).toUpperCase();
}

export function FreelanceBrief({ job, onBack }: { job: FreelanceJob; onBack: () => void }) {
  const { user } = useAuth();
  const { toast } = useDialog();
  // Honest rendering: only show what the poster actually specified.
  const deliverables = Array.isArray(job.deliverables) ? (job.deliverables as string[]) : [];
  const milestones = Array.isArray(job.milestones)
    ? (job.milestones as { title: string; weight: string }[])
    : [];
  const applyUrl = normalizeUrl((job.applyUrl || job.url || job.website) as string | undefined);

  const apply = async () => {
    if (!user) return toast("Sign in to apply for this gig.");
    await createApplication(user.uid, {
      title: (job.title || "Freelance gig").slice(0, 140),
      organizer: (job.clientName || "Client").slice(0, 160),
      category: "Freelance Work",
      status: "Applied",
      deadline: "TBA",
      website: applyUrl,
      notes: "Applied from the freelance work brief.",
    });
    if (applyUrl) {
      window.open(applyUrl, "_blank", "noopener,noreferrer");
      toast("Added to your tracker — finish applying on the listing.");
    } else {
      toast("Added to your tracker.");
    }
  };

  return (
    <div className="freelance-subview">
      <button className="ui-btn ui-btn--ghost ui-btn--sm" onClick={onBack}>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <polyline points="15 18 9 12 15 6" />
        </svg>
        Back
      </button>

      <div className="fl-brief-header" style={{ display: "flex", gap: 16, alignItems: "center", margin: "12px 0 20px" }}>
        <div className="fl-logo-box">{job.clientLogo || initials(job.clientName)}</div>
        <div>
          <h2 id="brief-title" style={{ margin: 0 }}>{job.title || "Freelance task"}</h2>
          <div className="fl-organizer">by <strong>{job.clientName || "Client"}</strong></div>
        </div>
      </div>

      <div className="detail-info-strip" style={{ marginBottom: 20 }}>
        <div className="detail-strip-item"><span className="detail-strip-label">Budget</span><span className="detail-strip-val">₹{(job.budget || 0).toLocaleString()}</span></div>
        <div className="detail-strip-item"><span className="detail-strip-label">Duration</span><span className="detail-strip-val">{job.duration || "N/A"}</span></div>
        <div className="detail-strip-item"><span className="detail-strip-label">Applicants</span><span className="detail-strip-val">{(job.reviews as number) || 0}</span></div>
        <div className="detail-strip-item"><span className="detail-strip-label">Posted</span><span className="detail-strip-val">{job.posted || "recently"}</span></div>
      </div>

      <div className="fl-brief-section-title">Skills required</div>
      <div id="brief-skills-box" style={{ display: "flex", flexWrap: "wrap", gap: 8, marginBottom: 20 }}>
        {(job.skills || []).map((s) => (
          <span key={s} className="fl-skill-tag" style={{ padding: "4px 10px", fontSize: 11, borderRadius: 4 }}>{s}</span>
        ))}
      </div>

      <div className="fl-brief-section-title">Deliverables</div>
      <ul id="brief-deliverables-box" style={{ margin: "8px 0 20px", padding: 0, listStyle: "none", display: "flex", flexDirection: "column", gap: 8 }}>
        {deliverables.length === 0 ? (
          <li style={{ fontSize: 13, color: "var(--text-muted)" }}>Not specified by the poster — check the listing.</li>
        ) : (
          deliverables.map((d) => (
            <li key={d} className="fl-brief-checklist-item" style={{ display: "flex", alignItems: "center", gap: 8, fontSize: 13 }}>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--success-green)" strokeWidth="3"><polyline points="20 6 9 17 4 12" /></svg>
              {d}
            </li>
          ))
        )}
      </ul>

      <div className="fl-brief-section-title">Milestones</div>
      <div id="brief-milestones-box" style={{ margin: "8px 0 24px", display: "flex", flexDirection: "column", gap: 8 }}>
        {milestones.length === 0 ? (
          <div style={{ fontSize: 13, color: "var(--text-muted)" }}>No milestones specified for this gig.</div>
        ) : (
          milestones.map((m, i) => (
            <div key={i} className="fl-milestone-row" style={{ display: "flex", justifyContent: "space-between", padding: "10px 14px", border: "1px solid var(--border-color)", borderRadius: 10 }}>
              <span className="fl-milestone-title">{i + 1}. {m.title}</span>
              <span className="fl-milestone-pct" style={{ fontWeight: 700, color: "var(--primary-blue)" }}>{m.weight}</span>
            </div>
          ))
        )}
      </div>

      <button className="ui-btn ui-btn--primary" onClick={apply}>
        {applyUrl ? "Track & apply on listing ↗" : "Apply for this gig"}
      </button>
    </div>
  );
}
