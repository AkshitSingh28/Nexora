"use client";

// Ported from settings.html — the two/three-column settings-grid: a settings-nav
// (9 sections) + settings-card content area + a right help panel. Account fields
// persist to users/{uid}; the danger zone files a deletion_requests doc.
import "@/styles/settings.css";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth-context";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { queueGmailCommand, requestAccountDeletion, saveProfile } from "@/lib/dashboard/mutations";

const PRIVACY_TOGGLES: Record<string, { key: string; label: string }[]> = {
  privacy: [
    { key: "showEmail", label: "Show email on public profile" },
    { key: "availableForHire", label: "Show \"Available for Hire\" badge" },
    { key: "discoverable", label: "Discoverable in search" },
  ],
  preferences: [
    { key: "emailDigest", label: "Weekly opportunity email digest" },
    { key: "reducedMotion", label: "Reduce motion / animations" },
  ],
};

const NAV = [
  { id: "account", label: "Account", icon: <><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" /><circle cx="12" cy="7" r="4" /></> },
  { id: "privacy", label: "Privacy & Visibility", icon: <><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" /></> },
  { id: "public", label: "Public Profile", icon: <><circle cx="12" cy="12" r="10" /><line x1="2" y1="12" x2="22" y2="12" /><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z" /></> },
  { id: "notifications", label: "Notifications", icon: <><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" /></> },
  { id: "connected", label: "Connected Accounts", icon: <><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71" /><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71" /></> },
  { id: "tracker", label: "Tracker & Auto Setup", icon: <><rect x="2" y="2" width="20" height="8" rx="2" /><rect x="2" y="14" width="20" height="8" rx="2" /></> },
  { id: "security", label: "Security", icon: <><rect x="3" y="11" width="18" height="11" rx="2" /><path d="M7 11V7a5 5 0 0 1 10 0v4" /></> },
  { id: "preferences", label: "Preferences", icon: <><line x1="4" y1="21" x2="4" y2="14" /><line x1="4" y1="10" x2="4" y2="3" /><line x1="12" y1="21" x2="12" y2="12" /><line x1="12" y1="8" x2="12" y2="3" /><line x1="20" y1="21" x2="20" y2="16" /><line x1="20" y1="12" x2="20" y2="3" /></> },
];

const inputStyle: React.CSSProperties = {
  width: "100%", padding: 12, borderRadius: 8, background: "var(--bg-surface, #fff)",
  border: "1px solid var(--border-color)", color: "var(--text-main)", fontFamily: "inherit", fontSize: 14,
};
const labelStyle: React.CSSProperties = { display: "block", fontSize: 13, marginBottom: 8, fontWeight: 600, color: "var(--text-main)" };

export default function SettingsPage() {
  const { user, logout } = useAuth();
  const router = useRouter();
  const { profile } = useDashboardData();
  const [section, setSection] = useState("account");
  const [editing, setEditing] = useState(false);
  const [saved, setSaved] = useState(false);
  const [form, setForm] = useState({ displayName: "", headline: "", phone: "", location: "", githubUrl: "", linkedinUrl: "" });
  const [toggles, setToggles] = useState<Record<string, boolean>>({ availableForHire: true, discoverable: true });
  const [gmailBusy, setGmailBusy] = useState<"" | "scanNow" | "disconnect">("");
  const [gmailNote, setGmailNote] = useState("");

  const flipToggle = (key: string) => {
    const next = { ...toggles, [key]: !toggles[key] };
    setToggles(next);
    if (user) saveProfile(user.uid, { settings: next });
  };

  useEffect(() => {
    if (!profile) return;
    setForm({
      displayName: String(profile.displayName ?? ""),
      headline: String(profile.headline ?? ""),
      phone: String(profile.phone ?? ""),
      location: String(profile.location ?? ""),
      githubUrl: String(profile.githubUrl ?? ""),
      linkedinUrl: String(profile.linkedinUrl ?? ""),
    });
    if (profile.settings) setToggles((t) => ({ ...t, ...(profile.settings as Record<string, boolean>) }));
  }, [profile]);

  const name = form.displayName || user?.displayName || user?.email || "Student profile";
  const avatar = `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=0f172a&color=fff&size=150`;

  const onSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return;
    await saveProfile(user.uid, form);
    setSaved(true);
    setEditing(false);
    setTimeout(() => setSaved(false), 2000);
  };

  const autoTracker = (profile?.autoTracker ?? null) as { status?: string; connectedAt?: { seconds?: number } } | null;
  const gmailConnected = autoTracker?.status === "connected";
  const connectedOn = autoTracker?.connectedAt?.seconds
    ? new Date(autoTracker.connectedAt.seconds * 1000).toLocaleDateString()
    : null;

  const runGmailCommand = async (type: "scanNow" | "disconnect") => {
    if (!user || gmailBusy) return;
    if (type === "disconnect" && !confirm("Disconnect Gmail Auto Tracker? Nexora will stop scanning for application updates.")) return;
    setGmailBusy(type);
    setGmailNote("");
    try {
      await queueGmailCommand(user.uid, type);
      setGmailNote(type === "scanNow" ? "Scan queued — check your notifications shortly." : "Disconnect queued.");
    } catch {
      setGmailNote("Something went wrong. Please try again.");
    } finally {
      setGmailBusy("");
    }
  };

  const onDelete = async () => {
    if (!user) return;
    if (!confirm("Request permanent deletion of your Nexora account? This files a deletion request and signs you out.")) return;
    await requestAccountDeletion(user.uid, user.email || "");
    await logout();
    router.push("/");
  };

  return (
    <div className="dashboard-scroll">
      <div style={{ marginBottom: 32 }}>
        <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 8 }}>Settings</h1>
        <p style={{ color: "var(--text-body)", fontSize: 14 }}>Manage your account, preferences and privacy.</p>
      </div>

      <div className="settings-grid">
        {/* Nav */}
        <div className="settings-nav">
          {NAV.map((n) => (
            <div key={n.id} className={`settings-nav-item${section === n.id ? " active" : ""}`} onClick={() => setSection(n.id)} role="button" tabIndex={0}>
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">{n.icon}</svg>
              {n.label}
            </div>
          ))}
          <div className="settings-nav-item danger" onClick={() => setSection("danger")} role="button" tabIndex={0}>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z" />
              <line x1="12" y1="9" x2="12" y2="13" /><line x1="12" y1="17" x2="12.01" y2="17" />
            </svg>
            Danger Zone
          </div>
        </div>

        {/* Content */}
        <div>
          {section === "account" && (
            <div className="settings-card">
              <div className="settings-card-header">
                <div>
                  <h3>Account Information</h3>
                  <p>Update your basic account details.</p>
                </div>
                <button type="button" onClick={() => setEditing((v) => !v)} className="ui-btn ui-btn--secondary ui-btn--sm">
                  {editing ? "Close" : "Edit"} {saved && "✓"}
                </button>
              </div>
              <div style={{ display: "flex", gap: 24, alignItems: "center", marginBottom: 24 }}>
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={avatar} alt="Avatar" style={{ width: 80, height: 80, borderRadius: "50%", objectFit: "cover" }} />
                <div>
                  <div style={{ display: "flex", alignItems: "center", gap: 12, marginBottom: 8 }}>
                    <h4 style={{ fontSize: 18, fontWeight: 700 }}>{name}</h4>
                    <span style={{ fontSize: 11, padding: "2px 8px", background: "var(--primary-purple-10)", color: "var(--primary-purple)", borderRadius: 99, fontWeight: 600 }}>
                      {form.headline || "Student"}
                    </span>
                  </div>
                  <div style={{ fontSize: 13, color: "var(--text-body)" }}>{user?.email || "—"}</div>
                </div>
              </div>
              {editing && (
                <form onSubmit={onSave} style={{ display: "flex", flexDirection: "column", gap: 16, borderTop: "1px solid var(--border-color)", paddingTop: 24 }}>
                  {([["displayName", "Full Name"], ["headline", "Headline / Role"], ["phone", "Phone Number"], ["location", "Location"]] as const).map(([f, l]) => (
                    <div key={f}>
                      <label style={labelStyle}>{l}</label>
                      <input style={inputStyle} value={form[f]} onChange={(e) => setForm((s) => ({ ...s, [f]: e.target.value }))} />
                    </div>
                  ))}
                  <button type="submit" className="ui-btn ui-btn--primary" style={{ alignSelf: "flex-start" }}>Save changes</button>
                </form>
              )}
            </div>
          )}

          {section === "connected" && (
            <div className="settings-card">
              <div className="settings-card-header">
                <div><h3>Connected Accounts</h3><p>Link your profiles so opportunities can trust your work.</p></div>
              </div>
              <form onSubmit={onSave} style={{ display: "flex", flexDirection: "column", gap: 16 }}>
                <div><label style={labelStyle}>GitHub URL</label><input style={inputStyle} type="url" value={form.githubUrl} onChange={(e) => setForm((s) => ({ ...s, githubUrl: e.target.value }))} placeholder="https://github.com/username" /></div>
                <div><label style={labelStyle}>LinkedIn URL</label><input style={inputStyle} type="url" value={form.linkedinUrl} onChange={(e) => setForm((s) => ({ ...s, linkedinUrl: e.target.value }))} placeholder="https://linkedin.com/in/username" /></div>
                <button type="submit" className="ui-btn ui-btn--primary" style={{ alignSelf: "flex-start" }}>{saved ? "Saved ✓" : "Connect"}</button>
              </form>
            </div>
          )}

          {section === "tracker" && (
            <div className="settings-card">
              <div className="settings-card-header"><div><h3>Tracker &amp; Auto Setup</h3><p>How your application pipeline stays updated.</p></div></div>

              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 16, padding: "16px 0", borderTop: "1px solid var(--border-color)", borderBottom: "1px solid var(--border-color)" }}>
                <div>
                  <div style={{ display: "flex", alignItems: "center", gap: 8, fontWeight: 700, fontSize: 14 }}>
                    Gmail Auto Tracker
                    <span style={{ fontSize: 11, fontWeight: 600, padding: "2px 8px", borderRadius: 99, background: gmailConnected ? "var(--primary-green-10)" : "#eef1f6", color: gmailConnected ? "var(--primary-green)" : "var(--text-muted)" }}>
                      {gmailConnected ? "Connected" : "Not connected"}
                    </span>
                  </div>
                  <div style={{ fontSize: 13, color: "var(--text-body)", marginTop: 4 }}>
                    {gmailConnected
                      ? `Read-only Gmail scanning is active${connectedOn ? ` since ${connectedOn}` : ""}.`
                      : "Gmail Auto Tracker is opt-in, read-only, and set up in the Nexora mobile app."}
                  </div>
                </div>
              </div>

              {gmailConnected ? (
                <div style={{ display: "flex", gap: 12, marginTop: 16, flexWrap: "wrap" }}>
                  <button type="button" className="ui-btn ui-btn--primary" disabled={!!gmailBusy} onClick={() => runGmailCommand("scanNow")}>
                    {gmailBusy === "scanNow" ? "Queuing…" : "Scan now"}
                  </button>
                  <button type="button" className="ui-btn ui-btn--danger" disabled={!!gmailBusy} onClick={() => runGmailCommand("disconnect")}>
                    {gmailBusy === "disconnect" ? "Queuing…" : "Disconnect"}
                  </button>
                </div>
              ) : (
                <p style={{ fontSize: 13, color: "var(--text-muted)", marginTop: 16 }}>
                  Open the Nexora mobile app → Settings → Auto Tracker to connect your inbox. Your tracker status will
                  appear here once connected.
                </p>
              )}

              {gmailNote && <p style={{ fontSize: 13, color: "var(--primary-purple)", marginTop: 12 }}>{gmailNote}</p>}
            </div>
          )}

          {section === "danger" && (
            <div className="settings-card" style={{ borderColor: "#fecaca" }}>
              <div className="settings-card-header"><div><h3 style={{ color: "var(--primary-red)" }}>Danger Zone</h3><p>Permanently delete your Nexora account and all associated data.</p></div></div>
              <button type="button" className="ui-btn ui-btn--danger" onClick={onDelete}>Delete account</button>
            </div>
          )}

          {(section === "privacy" || section === "preferences") && (
            <div className="settings-card">
              <div className="settings-card-header"><div><h3>{NAV.find((n) => n.id === section)?.label}</h3><p>These preferences are saved to your account.</p></div></div>
              {PRIVACY_TOGGLES[section].map((t) => (
                <div className="setting-row" key={t.key} style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                  <div className="setting-row-title">{t.label}</div>
                  <div
                    className={`toggle-switch${toggles[t.key] ? "" : " off"}`}
                    role="switch"
                    aria-checked={!!toggles[t.key]}
                    tabIndex={0}
                    onClick={() => flipToggle(t.key)}
                    style={{ cursor: "pointer", width: 40, height: 22, borderRadius: 99, position: "relative", flexShrink: 0, background: toggles[t.key] ? "var(--primary-purple)" : "#e2e8f0" }}
                  />
                </div>
              ))}
            </div>
          )}

          {["public", "notifications", "security"].includes(section) && (
            <div className="settings-card">
              <div className="settings-card-header"><div><h3>{NAV.find((n) => n.id === section)?.label}</h3><p>Manage your {NAV.find((n) => n.id === section)?.label.toLowerCase()} settings.</p></div></div>
              <p style={{ fontSize: 14, color: "var(--text-body)" }}>
                {section === "public" ? "Your public profile is shareable at /u/your-id. Manage what shows via Privacy & Visibility." :
                 section === "notifications" ? "Manage notification categories from the Notifications page preferences panel." :
                 "Your account is protected by Firebase Authentication. Email verification gates sensitive actions."}
              </p>
            </div>
          )}
        </div>

        {/* Right help panel */}
        <div>
          <div className="settings-card">
            <div className="settings-card-header"><div><h3>Need help?</h3></div></div>
            <p style={{ fontSize: 13, color: "var(--text-body)", lineHeight: 1.7, marginBottom: 16 }}>
              Your email is {user?.emailVerified ? "verified" : "not verified"}. Verify it to unlock posts, teams, and
              opportunity submissions.
            </p>
            <a href="/support" style={{ color: "var(--primary-purple)", fontSize: 13, fontWeight: 600 }}>Contact support &rarr;</a>
          </div>
        </div>
      </div>
    </div>
  );
}
