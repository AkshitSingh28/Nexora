"use client";

// Ported from freelance.html: an entry hub (3 entry cards + My Work / My Services
// stat panels) and a Find Work sub-view (work platforms + live job list). View
// switching mirrors the original #view-freelance-entry / #view-find-work toggle.
import "@/styles/freelance.css";
import { useMemo, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { useFreelanceJobs, type FreelanceJob } from "@/lib/hooks/useFreelanceJobs";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { useDialog } from "@/components/dashboard/DialogProvider";
import { computeTrackerCounts } from "@/lib/dashboard/tracker";
import { createNotification, postFreelanceJob, setProfileArray } from "@/lib/dashboard/mutations";
import { FreelanceBrief } from "@/components/dashboard/FreelanceBrief";

const PLATFORMS = [
  { logo: "IN", name: "Internshala", desc: "Internships & entry roles", url: "https://internshala.com" },
  { logo: "UN", name: "Unstop", desc: "Competitions & jobs", url: "https://unstop.com" },
  { logo: "IH", name: "InternHQ", desc: "Curated student internships", url: "https://internhq.com" },
  { logo: "DF", name: "Devfolio", desc: "Hackathons & builder gigs", url: "https://devfolio.co" },
  { logo: "FG", name: "Forage", desc: "Virtual work experience", url: "https://theforage.com" },
  { logo: "WF", name: "Wellfound", desc: "Startup roles", url: "https://wellfound.com" },
];

function initials(value?: string) {
  return String(value || "NX").slice(0, 2).toUpperCase();
}

export default function FreelancePage() {
  const { data: jobs = [], isLoading } = useFreelanceJobs();
  const { saved, applications, profile } = useDashboardData();
  const { user } = useAuth();
  const { dialog, toast } = useDialog();
  const counts = computeTrackerCounts(saved.length, applications);
  const servicePacks = (Array.isArray(profile?.servicePacks) ? profile!.servicePacks : []) as Array<Record<string, unknown>>;
  const svcCount = (status: string) => servicePacks.filter((s) => String(s.status || "draft").toLowerCase() === status).length;
  const [view, setView] = useState<"entry" | "find">("entry");
  const [search, setSearch] = useState("");
  const [brief, setBrief] = useState<FreelanceJob | null>(null);

  const createServicePack = async () => {
    const r = await dialog({
      title: "Create service pack",
      message: "Package a skill you can offer. It shows on your public profile once approved.",
      confirmText: "Create service",
      fields: [
        { name: "title", label: "Service title", placeholder: "Landing page in 5 days", required: true },
        { name: "price", label: "Price (₹)", type: "number", placeholder: "2500" },
        { name: "description", label: "What's included", type: "textarea", placeholder: "Scope, revisions, delivery" },
      ],
    });
    if (!r.confirmed) return;
    const title = (r.values.title || "").trim();
    if (!title) return toast("Add a service title.");
    if (!user) return toast("Sign in to create a service pack.");
    const existing = (Array.isArray(profile?.servicePacks) ? profile!.servicePacks : []) as unknown[];
    await setProfileArray(user.uid, "servicePacks", [{ title, price: r.values.price || "", description: r.values.description || "", status: "review", addedAt: new Date().toISOString() }, ...existing]);
    await createNotification(user.uid, "Service pack created", `${title} is pending review.`, { type: "Services", targetType: "service" });
    toast("Service pack created (pending review).");
  };

  const postGig = async () => {
    const r = await dialog({
      title: "Post a gig",
      message: "Share a task for other students to apply to.",
      confirmText: "Post gig",
      fields: [
        { name: "title", label: "Gig title", placeholder: "Flutter UI cleanup", required: true },
        { name: "clientName", label: "Posted by", placeholder: "Your name or org" },
        { name: "budget", label: "Budget (₹)", type: "number", placeholder: "3000" },
        { name: "duration", label: "Duration", placeholder: "2 weeks" },
        { name: "skills", label: "Skills (comma separated)", placeholder: "Flutter, Firebase" },
      ],
    });
    if (!r.confirmed) return;
    const title = (r.values.title || "").trim();
    if (!title) return toast("Add a gig title.");
    if (!user) return toast("Sign in to post a gig.");
    await postFreelanceJob(user.uid, {
      title,
      clientName: r.values.clientName || "Student lead",
      budget: Number(r.values.budget) || 0,
      duration: r.values.duration || "",
      skills: (r.values.skills || "").split(",").map((s) => s.trim()).filter(Boolean),
      posted: "just now",
    });
    await createNotification(user.uid, "Gig posted", `${title} is now live in Find Work.`, { type: "Posts", targetType: "gig" });
    toast("Gig posted to Find Work.");
  };

  const filtered = useMemo(() => {
    const q = search.toLowerCase();
    return jobs.filter((job) =>
      !q || `${job.title} ${job.clientName} ${job.category} ${(job.skills || []).join(" ")}`.toLowerCase().includes(q),
    );
  }, [jobs, search]);

  if (view === "find" && brief) {
    return (
      <div className="dashboard-scroll">
        <section className="freelance-subview">
          <FreelanceBrief job={brief} onBack={() => setBrief(null)} />
        </section>
      </div>
    );
  }

  if (view === "find") {
    return (
      <div className="dashboard-scroll">
        <section className="freelance-subview">
          <button className="ui-btn ui-btn--ghost ui-btn--sm" onClick={() => setView("entry")}>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <polyline points="15 18 9 12 15 6" />
            </svg>
            Back
          </button>
          <div className="fl-header-row">
            <div>
              <h2>Find Work</h2>
              <p style={{ fontSize: 13.5, color: "var(--text-body)", marginTop: 4 }}>
                Browse student-friendly tasks below, or jump straight to the platforms where new roles
                are posted daily.
              </p>
            </div>
          </div>

          <div className="fl-brief-section-title" style={{ marginTop: 4 }}>Explore work platforms</div>
          <div className="fl-platforms-grid">
            {PLATFORMS.map((p) => (
              <a key={p.name} className="fl-platform-card" href={p.url} target="_blank" rel="noopener noreferrer">
                <div className="fl-platform-logo">{p.logo}</div>
                <div className="fl-platform-info">
                  <strong>{p.name}</strong>
                  <span>{p.desc}</span>
                </div>
                <span className="fl-platform-go">Explore &rarr;</span>
              </a>
            ))}
          </div>

          <div className="fl-brief-section-title" style={{ marginTop: 24 }}>Student-friendly tasks</div>
          <div className="search-container" style={{ margin: "12px 0", maxWidth: 420 }}>
            <input type="text" className="search-input" placeholder="Search tasks…" value={search} onChange={(e) => setSearch(e.target.value)} />
          </div>
          <div id="fl-jobs-list" style={{ display: "grid", gap: 12 }}>
            {isLoading ? (
              <div className="empty-state">Loading tasks…</div>
            ) : filtered.length === 0 ? (
              <div className="empty-state">No tasks match your search.</div>
            ) : (
              filtered.map((job) => (
                <div className="fl-row-card" key={job.id}>
                  <div className="fl-logo-box">{job.clientLogo || initials(job.clientName)}</div>
                  <div className="fl-info-area">
                    <h3 className="fl-title">{job.title || "Freelance task"}</h3>
                    <div className="fl-organizer">by <strong>{job.clientName || "Client"}</strong></div>
                    <div className="fl-row-meta">
                      <span>{job.duration || "N/A"}</span>
                      <span>Posted {job.posted || "recently"}</span>
                    </div>
                  </div>
                  <div style={{ marginRight: 16, display: "flex", gap: 6 }}>
                    {(job.skills || []).slice(0, 3).map((s) => (
                      <span key={s} className="fl-skill-tag" style={{ padding: "3px 8px", fontSize: 10.5, borderRadius: 4 }}>{s}</span>
                    ))}
                  </div>
                  <div className="fl-budget-area">
                    <div className="fl-budget-val">₹{(job.budget || 0).toLocaleString()}</div>
                    <div className="fl-budget-label">Project Budget</div>
                  </div>
                  <div className="fl-actions-area" style={{ marginLeft: 12 }}>
                    <button className="ui-btn ui-btn--secondary ui-btn--sm" onClick={() => setBrief(job)}>
                      View Brief
                    </button>
                  </div>
                </div>
              ))
            )}
          </div>
        </section>
      </div>
    );
  }

  return (
    <div className="dashboard-scroll">
      <section className="freelance-subview">
        <div style={{ marginBottom: 24 }}>
          <h1 style={{ fontSize: 26, fontWeight: 800, color: "var(--text-main)", letterSpacing: "-0.02em" }}>Freelance</h1>
          <p style={{ color: "var(--text-body)", fontSize: 14, marginTop: 4 }}>
            Find student-friendly work, package your skills as service packs, or post a gig for other students.
          </p>
        </div>

        {/* Column count lives in freelance.css so the ≤900px collapse to a
            single column works — an inline style here would override it. */}
        <div className="freelance-entry-grid">
          <div className="freelance-entry-card">
            <div className="freelance-entry-icon icon-purple-bg">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <rect x="2" y="7" width="20" height="14" rx="2" ry="2" />
                <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16" />
              </svg>
            </div>
            <h2>Find Work</h2>
            <p>Explore freelance tasks and the top work platforms where students get hired.</p>
            <button className="ui-btn ui-btn--primary ui-btn--block" onClick={() => setView("find")}>
              Browse Work &rarr;
            </button>
          </div>
          <div className="freelance-entry-card">
            <div className="freelance-entry-icon icon-blue-bg">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
                <circle cx="9" cy="7" r="4" />
                <path d="M23 21v-2a4 4 0 0 0-3-3.87" />
                <path d="M16 3.13a4 4 0 0 1 0 7.75" />
              </svg>
            </div>
            <h2>Create Service Pack</h2>
            <p>Package what you can offer and showcase it on your public profile.</p>
            <button className="ui-btn ui-btn--secondary ui-btn--block" onClick={createServicePack}>
              Create Service &rarr;
            </button>
          </div>
          <div className="freelance-entry-card">
            <div className="freelance-entry-icon icon-purple-bg">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M12 5v14M5 12h14" />
              </svg>
            </div>
            <h2>Post a Gig</h2>
            <p>Companies and student leads can post a gig or opportunity for other students to apply to.</p>
            <button className="ui-btn ui-btn--secondary ui-btn--block" onClick={postGig}>
              Post a Gig &rarr;
            </button>
          </div>
        </div>

        <div className="freelance-stats-grid">
          <div className="freelance-panel">
            <div className="freelance-panel-header">
              <h3>My Work</h3>
              <button className="ui-btn ui-btn--ghost ui-btn--brand ui-btn--sm" onClick={() => setView("find")}>
                Manage Work &rarr;
              </button>
            </div>
            <div className="stat-pill-row">
              {[
                ["Saved", counts.Saved],
                ["Applied", counts.Applied],
                ["Ongoing", counts.Interview],
                ["Submitted", counts.Submitted],
                ["Completed", counts.Completed],
              ].map(([label, val]) => (
                <div className="stat-pill-item" key={label as string}>
                  <span className="stat-pill-val">{val}</span>
                  <span className="stat-pill-label">{label}</span>
                </div>
              ))}
            </div>
          </div>
          <div className="freelance-panel">
            <div className="freelance-panel-header">
              <h3>My Services</h3>
              <button className="ui-btn ui-btn--ghost ui-btn--brand ui-btn--sm">Manage Services &rarr;</button>
            </div>
            <div className="stat-pill-row">
              {([["Draft", "draft"], ["Review", "review"], ["Approved", "approved"], ["Visible", "visible"]] as const).map(([label, key]) => (
                <div className="stat-pill-item" key={label}>
                  <span className="stat-pill-val">{svcCount(key)}</span>
                  <span className="stat-pill-label">{label}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
