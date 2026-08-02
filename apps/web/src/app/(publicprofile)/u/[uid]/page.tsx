"use client";

// Public, shareable profile view (ported from profile.html). Loads the user doc
// by uid and renders the recruiter-facing profile. No auth required.
import { use, useEffect, useState } from "react";
import { doc, getDoc } from "firebase/firestore";
import { db } from "@/lib/firebase/client";

type Profile = Record<string, unknown> | null;

export default function PublicProfilePage({ params }: { params: Promise<{ uid: string }> }) {
  const { uid } = use(params);
  const [profile, setProfile] = useState<Profile>(undefined as unknown as Profile);
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    getDoc(doc(db, "users", uid))
      .then((snap) => setProfile(snap.exists() ? snap.data() : null))
      .catch(() => setProfile(null));
  }, [uid]);

  if (profile === undefined) {
    return <div style={{ padding: 60, textAlign: "center", color: "var(--text-muted)" }}>Loading profile…</div>;
  }
  if (profile === null) {
    return <div style={{ padding: 60, textAlign: "center", color: "var(--text-muted)" }}>This profile isn&apos;t available.</div>;
  }

  const name = String(profile.displayName || "Nexora Builder");
  const headline = String(profile.headline || "Student builder");
  const bio = String(profile.about || "");
  const location = String(profile.location || "");
  const skills = (Array.isArray(profile.skills) ? profile.skills : []) as string[];
  const projects = (Array.isArray(profile.projects) ? profile.projects : []) as Record<string, unknown>[];
  const achievements = (Array.isArray(profile.achievements) ? profile.achievements : []) as Record<string, unknown>[];
  const avatar = `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=1e293b&color=fff&size=240`;

  const share = () => {
    navigator.clipboard?.writeText(window.location.href).then(() => {
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    });
  };

  return (
    <main className="profile-container">
      <div className="cover-image" />
      <div className="profile-header-card">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={avatar} alt={name} className="profile-avatar-large" />
        <div className="profile-info-top">
          <div style={{ maxWidth: 600 }}>
            <div style={{ display: "flex", alignItems: "center", gap: 16, marginBottom: 8 }}>
              <h1 style={{ fontSize: 28, fontWeight: 800 }}>{name}</h1>
              <span className="badge-available"><span className="dot" /> Available for Hire</span>
            </div>
            <h2 style={{ fontSize: 16, fontWeight: 500, color: "var(--text-body)", marginBottom: 12 }}>{headline}</h2>
            {location && <div style={{ fontSize: 13, color: "var(--text-muted)", marginBottom: 20 }}>{location}</div>}
            {bio && <p style={{ fontSize: 14, lineHeight: 1.6, color: "var(--text-body)" }}>{bio}</p>}
          </div>
          <div style={{ display: "flex", gap: 12 }}>
            <button className="pp-btn-outline" onClick={share}>{copied ? "Link copied ✓" : "Share Profile"}</button>
            <button className="pp-btn-primary">Hire Me</button>
          </div>
        </div>
        <div className="stats-row">
          <div className="p-stat"><h3>{projects.length}</h3><p>Projects Built</p></div>
          <div className="p-stat"><h3>{achievements.length}</h3><p>Achievements</p></div>
          <div className="p-stat"><h3>{skills.length}</h3><p>Skills</p></div>
        </div>
      </div>

      <div className="content-grid">
        {/* Sidebar */}
        <div>
          <div className="side-card">
            <h3>Skills &amp; Tools</h3>
            {skills.length === 0 ? (
              <p style={{ fontSize: 13, color: "var(--text-muted)" }}>No skills listed.</p>
            ) : (
              <div className="tags-wrap">
                {skills.map((s) => (
                  <span className="tag" key={s}>{s}</span>
                ))}
              </div>
            )}
          </div>
          <div className="side-card">
            <h3>Recent Achievements</h3>
            {achievements.length === 0 ? (
              <p style={{ fontSize: 13, color: "var(--text-muted)" }}>No achievements yet.</p>
            ) : (
              achievements.slice(0, 4).map((a, i) => (
                <div className="timeline-item" key={i}>
                  <div className="tl-icon">🏆</div>
                  <div className="tl-content">
                    <h4>{String(a.title || "Achievement")}</h4>
                    <p>{String(a.issuer || a.description || "")}</p>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>

        {/* Main: portfolio */}
        <div>
          <div className="main-tabs" style={{ display: "flex", gap: 32, borderBottom: "1px solid var(--border-color)", marginBottom: 24 }}>
            <button className="active" style={{ background: "transparent", border: "none", fontSize: 14, fontWeight: 600, color: "var(--primary-purple)", paddingBottom: 16, borderBottom: "2px solid var(--primary-purple)", cursor: "pointer" }}>
              Portfolio
            </button>
          </div>
          {projects.length === 0 ? (
            <p style={{ color: "var(--text-muted)" }}>No public projects yet.</p>
          ) : (
            <div className="portfolio-grid">
              {projects.map((pr, i) => (
                <div className="portfolio-card" key={i}>
                  <div className="pc-img">🧩</div>
                  <div className="pc-body">
                    <h4 style={{ fontSize: 15, fontWeight: 700, marginBottom: 6 }}>{String(pr.title || "Project")}</h4>
                    <p style={{ fontSize: 13, color: "var(--text-body)" }}>{String(pr.description || "")}</p>
                    {typeof pr.url === "string" && pr.url && (
                      <a href={pr.url} target="_blank" rel="noopener noreferrer" style={{ color: "var(--primary-purple)", fontSize: 13, fontWeight: 600, marginTop: 10, display: "inline-block" }}>
                        View project ↗
                      </a>
                    )}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </main>
  );
}
