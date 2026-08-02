"use client";

// Top-header notification bell. Previously a plain link to /notifications with a
// hardcoded feel; now a live dropdown showing recent items + unread badge, with a
// "Mark all read" action and a "See all" link to the full notifications page.
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { useDashboardData, type Notification } from "@/lib/dashboard/DashboardData";
import { markNotificationRead } from "@/lib/dashboard/mutations";

const isUnread = (n: Notification) => (n.status || "new") !== "read";
const seconds = (n: Notification) =>
  (n.createdAt as { seconds?: number } | undefined)?.seconds ?? 0;

export function NotificationBell() {
  const router = useRouter();
  const { user } = useAuth();
  const { notifications } = useDashboardData();
  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);

  const unreadList = notifications.filter(isUnread);
  const unread = unreadList.length;
  const recent = [...notifications].sort((a, b) => seconds(b) - seconds(a)).slice(0, 6);

  useEffect(() => {
    if (!open) return;
    const onDoc = (e: MouseEvent) => {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) setOpen(false);
    };
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setOpen(false);
    };
    document.addEventListener("mousedown", onDoc);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onDoc);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  const markAll = async () => {
    if (!user) return;
    await Promise.all(unreadList.map((n) => markNotificationRead(user.uid, n.id)));
  };

  const openItem = (n: Notification) => {
    setOpen(false);
    if (user && isUnread(n)) void markNotificationRead(user.uid, n.id);
    router.push("/notifications");
  };

  return (
    <div className="notif-root" ref={rootRef}>
      <button
        type="button"
        className="notification-bell"
        onClick={() => setOpen((o) => !o)}
        aria-haspopup="menu"
        aria-expanded={open}
        aria-label="Notifications"
      >
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
          <path d="M13.73 21a2 2 0 0 1-3.46 0" />
        </svg>
        {unread > 0 && <span className="bell-badge">{unread > 9 ? "9+" : unread}</span>}
      </button>

      {open && (
        <div className="notif-dropdown" role="menu">
          <div className="notif-dd-head">
            <span>Notifications</span>
            {unread > 0 && (
              <button type="button" className="notif-dd-markall" onClick={markAll}>
                Mark all read
              </button>
            )}
          </div>
          <div className="notif-dd-list">
            {recent.length === 0 ? (
              <div className="notif-dd-empty">You&apos;re all caught up 🎉</div>
            ) : (
              recent.map((n) => (
                <button
                  key={n.id}
                  type="button"
                  className={`notif-dd-item${isUnread(n) ? " unread" : ""}`}
                  role="menuitem"
                  onClick={() => openItem(n)}
                >
                  <span className="notif-dd-title">{n.title || "Notification"}</span>
                  {n.body && <span className="notif-dd-body">{n.body}</span>}
                </button>
              ))
            )}
          </div>
          <button
            type="button"
            className="notif-dd-foot"
            onClick={() => {
              setOpen(false);
              router.push("/notifications");
            }}
          >
            See all notifications →
          </button>
        </div>
      )}
    </div>
  );
}
