"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { useAuth } from "@/lib/auth-context";
import { OrganizerDataProvider, useOrganizerData } from "@/lib/organizer/OrganizerData";
import { campusEventCommand, getInvitationsForUser } from "@/lib/campus-events";
import { markLastActiveWorkspace, useWorkspacePreferences } from "@/lib/workspace";
import type { OrganizationInvitation } from "@/lib/schemas";

type OrganizerTheme = "light" | "dark";

const ORGANIZER_THEME_KEY = "nexora-organizer-theme";

const links = [
  { href: "/organizer", label: "Overview", icon: "⌂" },
  { href: "/organizer/events", label: "Events", icon: "◇" },
  { href: "/organizer/participants", label: "Participants", icon: "◎" },
  { href: "/organizer/organization", label: "Organization", icon: "▣" },
  { href: "/organizer/settings", label: "Settings", icon: "⚙" },
];

function OrganizationPicker() {
  const { organizations, selectedOrganizationId, setSelectedOrganizationId } = useOrganizerData();
  if (!organizations.length) return <span>No organization yet</span>;
  return <select className="org-organization-picker" aria-label="Active organization" value={selectedOrganizationId} onChange={(event) => setSelectedOrganizationId(event.target.value)}>{organizations.map((organization) => <option key={organization.id} value={organization.id}>{organization.name}</option>)}</select>;
}

export function OrganizerShell({ children }: { children: ReactNode }) {
  const { user, loading } = useAuth();
  const pathname = usePathname();
  const router = useRouter();
  const { preferences, loading: workspaceLoading } = useWorkspacePreferences(user);
  const marked = useRef(false);
  const [theme, setTheme] = useState<OrganizerTheme>("dark");
  const [invitations, setInvitations] = useState<OrganizationInvitation[] | null>(null);
  const [invitationBusy, setInvitationBusy] = useState("");

  useEffect(() => {
    try {
      const savedTheme = window.localStorage.getItem(ORGANIZER_THEME_KEY);
      if (savedTheme === "light" || savedTheme === "dark") setTheme(savedTheme);
    } catch {
      // Keep the default theme when browser storage is unavailable.
    }
  }, []);

  const toggleTheme = () => {
    setTheme((currentTheme) => {
      const nextTheme = currentTheme === "dark" ? "light" : "dark";
      try {
        window.localStorage.setItem(ORGANIZER_THEME_KEY, nextTheme);
      } catch {
        // The toggle still works for this session when storage is unavailable.
      }
      return nextTheme;
    });
  };

  useEffect(() => {
    if (!loading && !user) router.replace(`/login?next=${encodeURIComponent(pathname)}`);
  }, [loading, user, router, pathname]);

  useEffect(() => {
    if (loading || workspaceLoading || !user || !preferences) return;
    if (!preferences.accountModes.includes("organizer")) {
      getInvitationsForUser(user).then((items) => {
        setInvitations(items);
        if (!items.length) router.replace(`/choose-workspace?next=${encodeURIComponent(pathname)}`);
      }).catch(() => router.replace(`/choose-workspace?next=${encodeURIComponent(pathname)}`));
      return;
    }
    getInvitationsForUser(user).then(setInvitations).catch(() => setInvitations([]));
    if (!marked.current && preferences.lastActiveWorkspace !== "organizer") {
      marked.current = true;
      void markLastActiveWorkspace(user.uid, "organizer");
    }
  }, [loading, workspaceLoading, user, preferences, router, pathname]);

  const respondToInvitation = async (invitation: OrganizationInvitation, accept: boolean) => {
    if (!user) return;
    setInvitationBusy(invitation.id);
    try {
      await campusEventCommand(user, accept ? "acceptOrganizationInvitation" : "declineOrganizationInvitation", { invitationId: invitation.id });
      setInvitations((current) => (current || []).filter((item) => item.id !== invitation.id));
      if (accept) {
        window.location.reload();
        return;
      }
      if (!accept && invitations?.length === 1) router.replace("/dashboard");
    } finally { setInvitationBusy(""); }
  };

  if (loading || workspaceLoading || !user || !preferences) return <div className="org-loading">Loading organizer workspace…</div>;
  if (!preferences.accountModes.includes("organizer")) {
    if (!invitations?.length) return <div className="org-loading">Checking organization invitations…</div>;
    return <div className="org-shell" data-theme={theme}><main className="org-invitation-screen"><div className="org-card"><div className="org-eyebrow">Organizer invitation</div><h1>Join an organization workspace</h1><p>Accepting adds organizer access to your existing Nexora identity. Your student workspace remains unchanged.</p><div className="org-event-list">{invitations.map((invitation) => <div className="org-event-row" key={invitation.id}><div><h3>{invitation.organizationName}</h3><p>{invitation.email} · {invitation.role.replaceAll("_", " ")}</p></div><button disabled={Boolean(invitationBusy)} className="org-btn org-btn-ghost" onClick={() => void respondToInvitation(invitation, false)}>Decline</button><button disabled={Boolean(invitationBusy)} className="org-btn org-btn-primary" onClick={() => void respondToInvitation(invitation, true)}>{invitationBusy === invitation.id ? "Accepting…" : "Accept"}</button></div>)}</div></div></main></div>;
  }

  return (
    <OrganizerDataProvider>
      <div className="org-shell" data-theme={theme}>
        <aside className="org-sidebar">
          <Link href="/dashboard" className="org-brand">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src="/assets/nexora-logo-mark-new.png" alt="" />
            <span>NEXORA</span>
          </Link>
          <div className="org-workspace-label">Organizer workspace</div>
          <nav>
            {links.map((link) => {
              const active = link.href === "/organizer" ? pathname === link.href : pathname.startsWith(link.href);
              return <Link key={link.href} href={link.href} className={active ? "active" : ""}><span>{link.icon}</span>{link.label}</Link>;
            })}
          </nav>
          <div className="org-sidebar-footer">
            {preferences.accountModes.includes("student") && <Link href="/dashboard">← Student workspace</Link>}
            <Link href="/campus-events">View public events</Link>
          </div>
        </aside>
        <div className="org-main">
          <header className="org-topbar">
            <div><strong>Campus Events</strong><OrganizationPicker /></div>
            <div className="org-topbar-actions">
              <button
                type="button"
                className="org-theme-toggle"
                onClick={toggleTheme}
                aria-label={`Switch to ${theme === "dark" ? "light" : "dark"} mode`}
                title={`Switch to ${theme === "dark" ? "light" : "dark"} mode`}
              >
                <span className="org-theme-icon" aria-hidden="true">{theme === "dark" ? "☀" : "☾"}</span>
                <span className="org-theme-label">{theme === "dark" ? "Light" : "Dark"}</span>
              </button>
              <div className="org-user"><span>{user.displayName || user.email}</span><span className="org-avatar">{(user.displayName || user.email || "N").slice(0, 1).toUpperCase()}</span></div>
            </div>
          </header>
          <main className="org-content">
            {!!invitations?.length && <section className="org-card" style={{ marginBottom: 20 }}><div className="org-eyebrow">Pending invitations</div><h2>Join another organization</h2><div className="org-event-list" style={{ marginTop: 14 }}>{invitations.map((invitation) => <div className="org-event-row" key={invitation.id}><div><h3>{invitation.organizationName}</h3><p>{invitation.role.replaceAll("_", " ")}</p></div><button disabled={Boolean(invitationBusy)} className="org-btn org-btn-ghost" onClick={() => void respondToInvitation(invitation, false)}>Decline</button><button disabled={Boolean(invitationBusy)} className="org-btn org-btn-primary" onClick={() => void respondToInvitation(invitation, true)}>Accept</button></div>)}</div></section>}
            {children}
          </main>
          <nav className="org-mobile-nav">
            {links.map((link) => <Link key={link.href} href={link.href} className={pathname === link.href ? "active" : ""}>{link.label}</Link>)}
          </nav>
        </div>
      </div>
    </OrganizerDataProvider>
  );
}
