"use client";

// Full port of my-profile.html: overview card + stats + 7 tabs. Overview is the
// original 3-column masonry (Complete Profile, Recent Achievements, Linked
// Profiles, Interests, Projects & Portfolio, Services I Offer). The Projects /
// Services / Achievements / Applications / Saved / Activity tabs are real panels
// wired to live profile arrays + dashboard data.
import "@/styles/my-profile.css";
import Link from "next/link";
import { useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { useDialog } from "@/components/dashboard/DialogProvider";
import { createNotification, prependProfileItem, setProfileArray } from "@/lib/dashboard/mutations";
import { normalizeUrl } from "@/lib/hooks/useOpportunities";

const TABS = ["overview", "projects", "services", "achievements", "applications", "saved", "activity"] as const;
type Tab = (typeof TABS)[number];

const cardStyle: React.CSSProperties = { background: "white", border: "1px solid var(--border-color)", borderRadius: 16, padding: 24 };
const h3Style: React.CSSProperties = { fontSize: 15, fontWeight: 700, marginBottom: 16, display: "flex", alignItems: "center", gap: 8 };
const linkStyle: React.CSSProperties = { color: "var(--primary-purple)", fontSize: 13, fontWeight: 600 };

function scoreProfile(p: Record<string, unknown>) {
  const checks: [string, boolean][] = [
    ["Add your name", !!p.displayName],
    ["Add a headline", !!p.headline],
    ["Write your about", !!p.about],
    ["Add your location", !!p.location],
    ["Add skills", Array.isArray(p.skills) && (p.skills as unknown[]).length > 0],
    ["Connect GitHub", !!p.githubUrl],
    ["Connect LinkedIn", !!p.linkedinUrl],
  ];
  const done = checks.filter((c) => c[1]).length;
  return { pct: Math.round((done / checks.length) * 100), checks };
}

export default function MyProfilePage() {
  const { user } = useAuth();
  const { profile, saved, applications } = useDashboardData();
  const { dialog, toast } = useDialog();
  const [tab, setTab] = useState<Tab>("overview");
  const p = profile || {};

  const addProject = async () => {
    const r = await dialog({
      title: "Add project",
      message: "Show work that proves your skills. Add an https project link when available.",
      confirmText: "Save project",
      fields: [
        { name: "title", label: "Project title", placeholder: "AI Study Assistant", required: true },
        { name: "description", label: "Description", type: "textarea", placeholder: "What it does and why it matters" },
        { name: "stack", label: "Tech / skills", placeholder: "Flutter, Firebase, Python" },
        { name: "url", label: "Project link", type: "url", placeholder: "https://github.com/username/project" },
      ],
    });
    if (!r.confirmed) return;
    const title = (r.values.title || "").trim().slice(0, 100);
    if (!title) return;
    const url = r.values.url ? normalizeUrl(r.values.url) : "";
    if (r.values.url && !url) return toast("Use an https project link or leave it blank.");
    if (!user) return toast("Sign in to save your project.");
    await prependProfileItem(user.uid, "projects", { title, description: (r.values.description || "").slice(0, 300), stack: (r.values.stack || "").slice(0, 160), url }, projects, 30);
    await createNotification(user.uid, "Project added", title, { type: "Projects", targetType: "profile" });
    toast("Project added to your profile.");
  };

  const addAchievement = async () => {
    const r = await dialog({
      title: "Add achievement",
      message: "Add wins, certificates, rankings, publications, volunteer milestones, or recognitions.",
      confirmText: "Save achievement",
      fields: [
        { name: "title", label: "Achievement title", placeholder: "Smart India Hackathon Finalist", required: true },
        { name: "issuer", label: "Issuer / event", placeholder: "Smart India Hackathon" },
        { name: "type", label: "Type", placeholder: "Winner, Finalist, Certificate" },
        { name: "date", label: "Date", placeholder: "2026" },
        { name: "url", label: "Proof link", type: "url", placeholder: "https://..." },
      ],
    });
    if (!r.confirmed) return;
    const title = (r.values.title || "").trim().slice(0, 120);
    if (!title) return;
    const url = r.values.url ? normalizeUrl(r.values.url) : "";
    if (r.values.url && !url) return toast("Use an https proof link or leave it blank.");
    if (!user) return toast("Sign in to save your achievement.");
    await prependProfileItem(user.uid, "achievements", { title, issuer: (r.values.issuer || "Nexora").slice(0, 120), type: (r.values.type || "Achievement").slice(0, 80), date: (r.values.date || String(new Date().getFullYear())).slice(0, 40), url, description: r.values.issuer || "" }, achievements, 50);
    await createNotification(user.uid, "Achievement added", title, { type: "Projects", targetType: "profile" });
    toast("Achievement added to your profile.");
  };

  const editInterests = async () => {
    const r = await dialog({
      title: "Edit interests",
      message: "Comma-separated interests shown on your profile.",
      confirmText: "Save",
      fields: [{ name: "interests", label: "Interests", value: (Array.isArray(p.interests) ? (p.interests as string[]).join(", ") : ""), placeholder: "AI, Web, Design" }],
    });
    if (!r.confirmed) return;
    if (!user) return toast("Sign in to save your interests.");
    await setProfileArray(user.uid, "interests", (r.values.interests || "").split(",").map((s) => s.trim()).filter(Boolean));
    toast("Interests updated.");
  };

  const name = String(p.displayName || user?.displayName || user?.email || "Student profile");
  const projects = (Array.isArray(p.projects) ? p.projects : []) as Record<string, unknown>[];
  const services = (Array.isArray(p.servicePacks) ? p.servicePacks : []) as Record<string, unknown>[];
  const achievements = (Array.isArray(p.achievements) ? p.achievements : []) as Record<string, unknown>[];
  const interests = (Array.isArray(p.interests) ? p.interests : []) as string[];
  const skills = (Array.isArray(p.skills) ? p.skills : []) as string[];
  const { pct, checks } = scoreProfile(p);
  const avatar = `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=0f172a&color=fff&size=150`;
  const github = String(p.githubUrl || "");
  const linkedin = String(p.linkedinUrl || "");
  const website = String(p.portfolioUrl || "");

  const emptyBox = (text: string) => (
    <div style={{ textAlign: "center", color: "var(--text-muted)", fontSize: 13, padding: "40px 0" }}>{text}</div>
  );

  return (
    <div className="dashboard-scroll">
      {/* Overview card */}
      <div className="profile-overview-card">
        <div className="profile-avatar-container">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={avatar} alt="Profile Avatar" />
        </div>
        <div className="profile-info-container">
          <div className="profile-name-row">
            <h1>{name}</h1>
            <Link href="/settings" className="ui-btn ui-btn--secondary ui-btn--sm">
              Edit Profile
            </Link>
          </div>
          <span style={{ display: "inline-block", background: "var(--primary-purple-10)", color: "var(--primary-purple)", padding: "2px 10px", borderRadius: 99, fontSize: 11, fontWeight: 600, marginBottom: 12, width: "fit-content" }}>
            {String(p.headline || "Student")}
          </span>
          <div className="profile-details-grid">
            <div><span>{user?.email || "—"}</span></div>
            <div><span>{String(p.phone || "Add phone")}</span></div>
            <div><span>{String(p.location || "Add location")}</span></div>
            <div>
              <span>
                {user?.metadata?.creationTime
                  ? `Member since ${new Date(user.metadata.creationTime).getFullYear()}`
                  : "Member"}
              </span>
            </div>
          </div>
          <div style={{ display: "flex", gap: 12 }}>
            <Link href={user ? `/u/${user.uid}` : "/settings"} className="ui-btn ui-btn--primary">View Public Profile</Link>
          </div>
        </div>
        <div className="profile-vertical-divider" />
        <div className="profile-stats-container">
          <div className="profile-stat-box">
            <h3>Profile Strength</h3>
            <div className="profile-strength-ring">
              <span style={{ fontSize: 18, fontWeight: 800, lineHeight: 1 }}>{pct}%</span>
              <span style={{ fontSize: 10, color: "var(--text-muted)", fontWeight: 600 }}>complete</span>
            </div>
            <Link href="/settings" className="profile-stat-link">Improve Profile &rarr;</Link>
          </div>
          <div className="profile-stat-box">
            <h3>Opportunities Applied</h3>
            <div className="profile-stat-value">{applications.length}</div>
            <div style={{ fontSize: 12, color: "var(--text-muted)" }}>Total</div>
            <Link href="/track" className="profile-stat-link">View Applications &rarr;</Link>
          </div>
          <div className="profile-stat-box">
            <h3>Saved</h3>
            <div className="profile-stat-value">{saved.length}</div>
            <div style={{ fontSize: 12, color: "var(--text-muted)" }}>Bookmarks</div>
            <Link href="/discover" className="profile-stat-link">Explore &rarr;</Link>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div className="profile-tabs-container">
        {TABS.map((t) => (
          <button key={t} className={`profile-tab${tab === t ? " active" : ""}`} onClick={() => setTab(t)} style={{ textTransform: "capitalize" }}>
            {t}
          </button>
        ))}
      </div>

      {/* OVERVIEW */}
      {tab === "overview" && (
        <div className="profile-tab-panel active">
          <div className="profile-grid">
            {/* Col 1 */}
            <div className="profile-grid-col">
              <div style={cardStyle}>
                <h3 style={h3Style}>Complete Your Profile</h3>
                <p style={{ fontSize: 13, color: "var(--text-body)", marginBottom: 16 }}>You&apos;re {pct}% complete. Finish the rest to boost visibility.</p>
                <ul style={{ display: "flex", flexDirection: "column", gap: 10, marginBottom: 20 }}>
                  {checks.map(([label, done]) => (
                    <li key={label} style={{ display: "flex", alignItems: "center", gap: 8, fontSize: 13, color: done ? "var(--text-main)" : "var(--text-muted)" }}>
                      <span style={{ color: done ? "var(--primary-green)" : "var(--text-muted)" }}>{done ? "✓" : "○"}</span> {label}
                    </li>
                  ))}
                </ul>
                <Link href="/settings" className="ui-btn ui-btn--primary ui-btn--sm">Improve Profile</Link>
              </div>
              <div style={cardStyle}>
                <h3 style={h3Style}><span style={{ fontSize: 18 }}>🏆</span> Recent Achievements</h3>
                {achievements.length === 0 ? emptyBox("No achievements yet.") : (
                  <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
                    {achievements.slice(0, 3).map((a, i) => (
                      <div key={i} style={{ fontSize: 13 }}><strong>{String(a.title || "Achievement")}</strong><div style={{ color: "var(--text-muted)" }}>{String(a.description || "")}</div></div>
                    ))}
                  </div>
                )}
              </div>
            </div>
            {/* Col 2 */}
            <div className="profile-grid-col">
              <div style={cardStyle}>
                <h3 style={h3Style}>Linked Profiles</h3>
                <ul style={{ display: "flex", flexDirection: "column", gap: 14, marginBottom: 16 }}>
                  {[["GitHub", github], ["LinkedIn", linkedin], ["Website", website]].map(([label, val]) => (
                    <li key={label} style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                      <span style={{ fontSize: 13, fontWeight: 600 }}>{label}</span>
                      <span style={{ fontSize: 12, color: val ? "var(--primary-purple)" : "var(--text-muted)" }}>{val ? "Connected" : "Not connected"}</span>
                    </li>
                  ))}
                </ul>
                <Link href="/settings" style={linkStyle}>Manage Links &rarr;</Link>
              </div>
              <div style={cardStyle}>
                <h3 style={{ ...h3Style, justifyContent: "space-between" }}>
                  Interests
                  <button onClick={editInterests} className="ui-btn ui-btn--ghost ui-btn--sm">Edit</button>
                </h3>
                {interests.length === 0 ? (
                  <span style={{ fontSize: 12, color: "var(--text-muted)" }}>No interests added yet.</span>
                ) : (
                  <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                    {interests.map((it) => (
                      <span key={it} style={{ fontSize: 12, padding: "4px 10px", background: "var(--primary-purple-10)", color: "var(--primary-purple)", borderRadius: 99 }}>{it}</span>
                    ))}
                  </div>
                )}
              </div>
            </div>
            {/* Col 3 */}
            <div className="profile-grid-col">
              <div style={cardStyle}>
                <h3 style={h3Style}>Projects &amp; Portfolio</h3>
                <div style={{ display: "flex", gap: 24, marginBottom: 16 }}>
                  <div><div style={{ fontSize: 18, fontWeight: 800 }}>{projects.length}</div><div style={{ fontSize: 11, color: "var(--text-muted)" }}>Projects</div></div>
                  <div><div style={{ fontSize: 18, fontWeight: 800 }}>{new Set(projects.flatMap((pr) => (Array.isArray(pr.stack) ? (pr.stack as string[]) : []))).size}</div><div style={{ fontSize: 11, color: "var(--text-muted)" }}>Technologies</div></div>
                  <div><div style={{ fontSize: 18, fontWeight: 800 }}>{projects.filter((pr) => pr.featured).length}</div><div style={{ fontSize: 11, color: "var(--text-muted)" }}>Featured</div></div>
                </div>
                <button className="profile-tab" onClick={() => setTab("projects")} style={linkStyle}>Manage Projects &rarr;</button>
              </div>
              <div style={cardStyle}>
                <h3 style={h3Style}>Services I Offer</h3>
                <div style={{ display: "flex", gap: 24, marginBottom: 16 }}>
                  <div><div style={{ fontSize: 18, fontWeight: 800 }}>{services.length}</div><div style={{ fontSize: 11, color: "var(--text-muted)" }}>Services</div></div>
                  <div><div style={{ fontSize: 18, fontWeight: 800 }}>{services.filter((s) => String(s.status).toLowerCase() === "approved").length}</div><div style={{ fontSize: 11, color: "var(--text-muted)" }}>Approved</div></div>
                  <div><div style={{ fontSize: 18, fontWeight: 800 }}>{services.filter((s) => String(s.status).toLowerCase() === "review").length}</div><div style={{ fontSize: 11, color: "var(--text-muted)" }}>Under Review</div></div>
                </div>
                <Link href="/freelance" style={linkStyle}>Manage Services &rarr;</Link>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* PROJECTS */}
      {tab === "projects" && (
        <div className="profile-tab-panel active">
          <div style={cardStyle}>
            <h3 style={{ ...h3Style, fontSize: 18 }}>Projects &amp; Portfolio</h3>
            <p style={{ fontSize: 14, color: "var(--text-body)", marginBottom: 20 }}>All academic and personal projects that solve real-world problems.</p>
            <button className="ui-btn ui-btn--primary" style={{ marginBottom: 20 }} onClick={addProject}>Add Project</button>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(280px, 1fr))", gap: 20 }}>
              {projects.length === 0 ? emptyBox("No projects yet. Add your first project.") : projects.map((pr, i) => (
                <div key={i} style={{ ...cardStyle, border: "1px solid var(--border-color)" }}>
                  <strong>{String(pr.title || "Project")}</strong>
                  <p style={{ fontSize: 13, color: "var(--text-body)", marginTop: 6 }}>{String(pr.description || "")}</p>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* SERVICES */}
      {tab === "services" && (
        <div className="profile-tab-panel active">
          <div style={cardStyle}>
            <h3 style={{ ...h3Style, fontSize: 18 }}>Services I Offer</h3>
            <p style={{ fontSize: 14, color: "var(--text-body)", marginBottom: 20 }}>Freelance services that help clients and teams build better digital solutions.</p>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(280px, 1fr))", gap: 20 }}>
              {services.length === 0 ? emptyBox("No services yet. Create one from Freelance.") : services.map((s, i) => (
                <div key={i} style={cardStyle}><strong>{String(s.title || "Service")}</strong><p style={{ fontSize: 13, color: "var(--text-body)", marginTop: 6 }}>{String(s.status || "")}</p></div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* ACHIEVEMENTS */}
      {tab === "achievements" && (
        <div className="profile-tab-panel active">
          <div style={cardStyle}>
            <h3 style={{ ...h3Style, fontSize: 18 }}>🏆 Achievements &amp; Milestones</h3>
            <p style={{ fontSize: 14, color: "var(--text-body)", marginBottom: 20 }}>Competitive wins, hackathon placements, and official recognitions.</p>
            <button className="ui-btn ui-btn--primary" style={{ marginBottom: 20 }} onClick={addAchievement}>Add Achievement</button>
            <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
              {achievements.length === 0 ? emptyBox("No achievements yet.") : achievements.map((a, i) => (
                <div key={i} style={cardStyle}><strong>{String(a.title || "Achievement")}</strong><p style={{ fontSize: 13, color: "var(--text-body)", marginTop: 6 }}>{String(a.description || "")}</p></div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* APPLICATIONS */}
      {tab === "applications" && (
        <div className="profile-tab-panel active">
          <div style={cardStyle}>
            <h3 style={{ ...h3Style, fontSize: 18 }}>Opportunity Applications</h3>
            <p style={{ fontSize: 14, color: "var(--text-body)", marginBottom: 20 }}>Track the status of your applications for jobs, internships, and hackathons.</p>
            <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              {applications.length === 0 ? emptyBox("No applications yet.") : applications.map((a) => (
                <div key={a.id} style={{ ...cardStyle, display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                  <div><strong>{a.title || "Application"}</strong><div style={{ fontSize: 12, color: "var(--text-muted)" }}>{a.category || "Opportunity"}</div></div>
                  <span style={{ fontSize: 12, padding: "4px 10px", background: "var(--primary-purple-10)", color: "var(--primary-purple)", borderRadius: 99 }}>{a.status || "Saved"}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* SAVED */}
      {tab === "saved" && (
        <div className="profile-tab-panel active">
          <div style={cardStyle}>
            <h3 style={{ ...h3Style, fontSize: 18 }}>Saved Opportunities</h3>
            <p style={{ fontSize: 14, color: "var(--text-body)", marginBottom: 20 }}>Opportunities you bookmarked to apply later.</p>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(280px, 1fr))", gap: 20 }}>
              {saved.length === 0 ? emptyBox("No saved opportunities.") : saved.map((s) => (
                <div key={s.id} style={cardStyle}><strong>{String(s.title || "Opportunity")}</strong><p style={{ fontSize: 13, color: "var(--text-body)", marginTop: 6 }}>{String(s.category || "")}</p></div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* ACTIVITY */}
      {tab === "activity" && (
        <div className="profile-tab-panel active">
          <div style={cardStyle}>
            <h3 style={{ ...h3Style, fontSize: 18 }}>Recent Activity</h3>
            <p style={{ fontSize: 14, color: "var(--text-body)", marginBottom: 20 }}>A timeline of your recent interactions on Nexora.</p>
            {applications.length === 0 && saved.length === 0
              ? emptyBox("No activity yet.")
              : (
                <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
                  {applications.slice(0, 5).map((a) => (
                    <div key={a.id} style={{ fontSize: 13 }}>Applied to <strong>{a.title}</strong> — {a.status || "Saved"}</div>
                  ))}
                  {saved.slice(0, 5).map((s) => (
                    <div key={s.id} style={{ fontSize: 13 }}>Saved <strong>{String(s.title || "an opportunity")}</strong></div>
                  ))}
                </div>
              )}
          </div>
        </div>
      )}
    </div>
  );
}
