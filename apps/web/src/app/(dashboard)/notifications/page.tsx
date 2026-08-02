"use client";

// Ported from notifications.html: header + filter tabs + notif-grid (list card +
// side panel with summary and preferences). Wired to users/{uid}/notifications,
// with mark-all-read, per-item mark read, and persistent preference toggles.
import "@/styles/notifications.css";
import { useEffect, useMemo, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { useDialog } from "@/components/dashboard/DialogProvider";
import { deleteNotification, markNotificationRead, savePreferences } from "@/lib/dashboard/mutations";

const TABS = ["all", "unread", "important", "applications", "projects", "services", "system"];
const PREFS = [
  { key: "applications", label: "Application updates" },
  { key: "freelance", label: "Freelance & services" },
  { key: "system", label: "System & security" },
];

export default function NotificationsPage() {
  const { user } = useAuth();
  const { toast } = useDialog();
  const { notifications, profile } = useDashboardData();
  const [filter, setFilter] = useState("all");
  const [prefs, setPrefs] = useState<Record<string, boolean>>({ applications: true, freelance: true, system: false });

  useEffect(() => {
    if (profile?.notificationPrefs) setPrefs({ ...prefs, ...(profile.notificationPrefs as Record<string, boolean>) });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [profile]);

  const filtered = useMemo(() => {
    if (filter === "all") return notifications;
    if (filter === "unread") return notifications.filter((n) => (n.status || "new") !== "read");
    return notifications.filter((n) => (n.type || "").toLowerCase().includes(filter));
  }, [notifications, filter]);

  const unread = notifications.filter((n) => (n.status || "new") !== "read").length;

  const markAllRead = () => {
    if (!user) return;
    const unreadItems = notifications.filter((n) => (n.status || "new") !== "read");
    if (unreadItems.length === 0) return toast("No unread notifications.");
    unreadItems.forEach((n) => markNotificationRead(user.uid, n.id));
    toast(`Marked ${unreadItems.length} notification${unreadItems.length === 1 ? "" : "s"} as read.`);
  };

  const togglePref = (key: string) => {
    const next = { ...prefs, [key]: !prefs[key] };
    setPrefs(next);
    if (user) savePreferences(user.uid, next);
  };

  return (
    <div className="dashboard-scroll">
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-end", marginBottom: 24 }}>
        <div>
          <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 8 }}>Notifications</h1>
          <p style={{ color: "var(--text-body)", fontSize: 14 }}>Stay updated with what matters.</p>
        </div>
        <div style={{ display: "flex", gap: 12 }}>
          <button onClick={markAllRead} className="ui-btn ui-btn--secondary ui-btn--sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <polyline points="20 6 9 17 4 12" />
            </svg>
            Mark all as read
          </button>
        </div>
      </div>

      <div className="notif-tabs">
        {TABS.map((t) => (
          <button key={t} type="button" className={`notif-tab${filter === t ? " active" : ""}`} onClick={() => setFilter(t)} style={{ textTransform: "capitalize" }}>
            {t}
            <span className="notif-tab-count">
              {t === "all" ? notifications.length : t === "unread" ? unread : notifications.filter((n) => (n.type || "").toLowerCase().includes(t)).length}
            </span>
          </button>
        ))}
      </div>

      <div className="notif-grid">
        <div className="notif-list-card">
          {filtered.length === 0 ? (
            <div className="notif-empty">
              <strong>No notifications</strong>
              Your alerts, verification notes, and product updates will appear here.
            </div>
          ) : (
            filtered.map((note) => {
              const isUnread = (note.status || "new") !== "read";
              return (
                <div key={note.id} className={`notif-item${isUnread ? " unread" : ""}`}>
                  <div className="notif-icon">NT</div>
                  <div className="notif-content">
                    <div className="notif-title">{note.title || "Notification"}</div>
                    <div className="notif-desc">{note.body || ""}</div>
                    <div className="notif-meta">
                      <span className="notif-tag">{note.type || "Update"}</span>
                      <span className="notif-time">{isUnread ? "new" : "read"}</span>
                    </div>
                    <div className="notif-actions">
                      {isUnread && (
                        <button type="button" data-read onClick={() => user && markNotificationRead(user.uid, note.id)}>
                          Mark read
                        </button>
                      )}
                      <button type="button" data-delete onClick={() => user && deleteNotification(user.uid, note.id)}>
                        Dismiss
                      </button>
                    </div>
                  </div>
                </div>
              );
            })
          )}
        </div>

        <div>
          <div className="side-panel-card">
            <h3>Summary</h3>
            <div className="summary-grid">
              <div className="summary-box">
                <div className="summary-box-icon">●</div>
                <div>
                  <strong>{notifications.length}</strong>
                  <span>Total</span>
                </div>
              </div>
              <div className="summary-box">
                <div className="summary-box-icon">●</div>
                <div>
                  <strong>{unread}</strong>
                  <span>Unread</span>
                </div>
              </div>
            </div>
          </div>

          <div className="side-panel-card">
            <h3>Notification preferences</h3>
            {PREFS.map((p) => (
              <div className="pref-item" key={p.key}>
                <div className="pref-item-left">
                  <div className="pref-icon">🔔</div>
                  {p.label}
                </div>
                <div
                  className={`toggle-switch${prefs[p.key] ? "" : " off"}`}
                  role="switch"
                  aria-checked={!!prefs[p.key]}
                  tabIndex={0}
                  onClick={() => togglePref(p.key)}
                  style={{ cursor: "pointer" }}
                />
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
