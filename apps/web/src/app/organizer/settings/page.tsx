"use client";

import { useAuth } from "@/lib/auth-context";

export default function OrganizerSettingsPage() {
  const { user } = useAuth();
  return <><div className="org-page-head"><div><div className="org-eyebrow">Settings</div><h1>Workspace settings</h1><p>Your verified Nexora identity and organization role control every organizer action.</p></div></div><div className="org-grid org-grid-2"><div className="org-card"><h3>Organizer identity</h3><p>{user?.displayName || "Nexora organizer"}<br/>{user?.email}</p><span className={`org-status org-status-${user?.emailVerified ? "published" : "pending_review"}`}>{user?.emailVerified ? "Verified email" : "Verification required"}</span></div><div className="org-card"><h3>Publication controls</h3><p>Authorized organization members can create drafts. Only a Nexora administrator can approve a public event.</p></div><div className="org-card"><h3>Data handling</h3><p>Collect only information required to run the event. Participant answers, exports, attendance, and payment references are restricted and audited.</p></div><div className="org-card"><h3>Payment responsibility</h3><p>UPI fees go directly to the organization account. Organizers verify references and handle refunds; Nexora never receives event funds.</p></div></div></>;
}
