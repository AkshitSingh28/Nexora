"use client";

// The account dropdown used by both the sidebar profile card and the top-header
// user block. Provides the previously-missing menu: My Profile, Settings, public
// profile, and Log out (the only place logout() is reachable in the chrome).
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { useDashboardData } from "@/lib/dashboard/DashboardData";
import { useDialog } from "@/components/dashboard/DialogProvider";
import { Avatar, avatarUrl } from "@/components/dashboard/Avatar";

const chevron = (
  <svg className="chevron" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
    <polyline points="6 9 12 15 18 9" />
  </svg>
);

export function AccountMenu({ variant }: { variant: "sidebar" | "header" }) {
  const router = useRouter();
  const { user, loading, logout } = useAuth();
  const { profile } = useDashboardData();
  const { dialog } = useDialog();
  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);

  const name = user?.displayName || user?.email?.split("@")[0] || "Your account";
  const email = user?.email || "";
  const role =
    (typeof profile?.headline === "string" && profile.headline) ||
    (typeof profile?.role === "string" && profile.role) ||
    "Builder";
  const photo = avatarUrl(user?.photoURL, name);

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

  const handleLogout = async () => {
    setOpen(false);
    const { confirmed } = await dialog({
      title: "Log out of Nexora?",
      message: "You'll need to sign in again to access your dashboard.",
      confirmText: "Log out",
      cancelText: "Stay signed in",
      variant: "danger",
    });
    if (!confirmed) return;
    await logout();
    router.push("/login");
  };

  const menu = (
    <div className="account-menu" role="menu">
      <div className="account-menu-head">
        <Avatar src={photo} name={name} className="account-menu-avatar" />
        <div className="account-menu-id">
          <span className="account-menu-name">{name}</span>
          {email && <span className="account-menu-email">{email}</span>}
        </div>
      </div>
      <div className="account-menu-sep" />
      <Link className="account-menu-item" role="menuitem" href="/my-profile" onClick={() => setOpen(false)}>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
          <circle cx="12" cy="7" r="4" />
        </svg>
        My Profile
      </Link>
      <Link className="account-menu-item" role="menuitem" href="/settings" onClick={() => setOpen(false)}>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="12" r="3" />
          <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" />
        </svg>
        Settings
      </Link>
      <a className="account-menu-item" role="menuitem" href="https://organisers.tonexora.com/signin" onClick={() => setOpen(false)}>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <rect x="3" y="4" width="18" height="17" rx="2" />
          <path d="M8 2v4M16 2v4M3 10h18" />
        </svg>
        Nexora Organisers
      </a>
      {user?.uid && (
        <Link className="account-menu-item" role="menuitem" href={`/u/${user.uid}`} onClick={() => setOpen(false)}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <circle cx="12" cy="12" r="10" />
            <line x1="2" y1="12" x2="22" y2="12" />
            <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z" />
          </svg>
          View public profile
        </Link>
      )}
      <div className="account-menu-sep" />
      <button type="button" className="account-menu-item danger" role="menuitem" onClick={handleLogout}>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
          <polyline points="16 17 21 12 16 7" />
          <line x1="21" y1="12" x2="9" y2="12" />
        </svg>
        Log out
      </button>
    </div>
  );

  // While auth resolves, show a skeleton instead of a placeholder name that pops.
  if (loading && !user) {
    return (
      <div className={`account-menu-root account-menu-root--${variant}`}>
        <div className={`account-skeleton account-skeleton--${variant}`} aria-hidden="true">
          <span className="chrome-skeleton chrome-skeleton--avatar" />
          {variant === "sidebar" && (
            <span className="account-skeleton-lines">
              <span className="chrome-skeleton chrome-skeleton--line" />
              <span className="chrome-skeleton chrome-skeleton--line short" />
            </span>
          )}
        </div>
      </div>
    );
  }

  return (
    <div className={`account-menu-root account-menu-root--${variant}`} ref={rootRef}>
      {variant === "sidebar" ? (
        <button
          type="button"
          className={`user-profile${open ? " open" : ""}`}
          onClick={() => setOpen((o) => !o)}
          aria-haspopup="menu"
          aria-expanded={open}
        >
          <Avatar src={photo} name={name} className="avatar-img" />
          <div className="user-info">
            <span className="user-name" id="sidebar-profile-name">{name}</span>
            <span className="user-role">{role}</span>
          </div>
          {chevron}
        </button>
      ) : (
        <button
          type="button"
          className={`header-user${open ? " open" : ""}`}
          onClick={() => setOpen((o) => !o)}
          aria-haspopup="menu"
          aria-expanded={open}
        >
          <Avatar src={photo} name={name} className="header-avatar" />
          <div className="user-dropdown">
            <span>{name}</span>
            {chevron}
          </div>
        </button>
      )}
      {open && menu}
    </div>
  );
}
