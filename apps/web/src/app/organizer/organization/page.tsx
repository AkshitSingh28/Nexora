"use client";

import { useEffect, useMemo, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { campusEventCommand, getOrganizationMembers, getPendingInvitationsForOrganization } from "@/lib/campus-events";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import type { OrganizationInvitation, OrganizationMember } from "@/lib/schemas";

const MEMBER_ROLES = ["admin", "event_manager", "check_in_staff", "viewer"] as const;
const roleLabel = (role: string) => role.replaceAll("_", " ");

export default function OrganizerOrganizationPage() {
  const { user } = useAuth();
  const { organizations, selectedOrganization: org, setSelectedOrganizationId, loading, refresh } = useOrganizerData();
  const [message, setMessage] = useState("");
  const [saving, setSaving] = useState(false);
  const [createMode, setCreateMode] = useState(false);
  const [members, setMembers] = useState<OrganizationMember[]>([]);
  const [membersLoading, setMembersLoading] = useState(false);
  const [invitations, setInvitations] = useState<OrganizationInvitation[]>([]);
  const currentMember = useMemo(() => members.find((member) => member.uid === user?.uid), [members, user?.uid]);
  const canManage = currentMember?.role === "owner" || currentMember?.role === "admin";

  const loadMembers = async () => {
    if (!org?.id) { setMembers([]); return; }
    setMembersLoading(true);
    try {
      const loadedMembers = await getOrganizationMembers(org.id);
      setMembers(loadedMembers);
      const role = loadedMembers.find((member) => member.uid === user?.uid)?.role;
      if (user && (role === "owner" || role === "admin")) setInvitations(await getPendingInvitationsForOrganization(user, org.id));
      else setInvitations([]);
    }
    catch { setMessage("Could not load organization members."); }
    finally { setMembersLoading(false); }
  };

  useEffect(() => { setMessage(""); setCreateMode(false); void loadMembers(); }, [org?.id]); // eslint-disable-line react-hooks/exhaustive-deps

  const save = async (form: HTMLFormElement) => {
    if (!user) return;
    const data = new FormData(form); setSaving(true); setMessage("");
    const creating = createMode || !org;
    const payload = { organizationId: creating ? undefined : org?.id, name: data.get("name"), type: data.get("type"), description: data.get("description"), website: data.get("website"), contactEmail: data.get("contactEmail") };
    try {
      const result = await campusEventCommand<{ organization?: { id?: string } }>(user, creating ? "createOrganization" : "updateOrganization", payload);
      await refresh();
      if (result.organization?.id) setSelectedOrganizationId(result.organization.id);
      setCreateMode(false);
      setMessage(creating ? "Organization created and submitted for verification." : "Organization updated.");
    } catch (err) { setMessage(err instanceof Error ? err.message : "Could not save organization."); }
    finally { setSaving(false); }
  };

  const inviteMember = async (form: HTMLFormElement) => {
    if (!user || !org?.id) return;
    const data = new FormData(form); setSaving(true); setMessage("");
    try {
      await campusEventCommand(user, "inviteOrganizationMember", { organizationId: org.id, email: data.get("email"), role: data.get("role") });
      form.reset(); await loadMembers(); setMessage("Invitation created. Access begins after the user accepts it.");
    } catch (err) { setMessage(err instanceof Error ? err.message : "Could not add this member."); }
    finally { setSaving(false); }
  };

  const revokeInvitation = async (invitation: OrganizationInvitation) => {
    if (!user || !window.confirm(`Revoke the invitation for ${invitation.email}?`)) return;
    setSaving(true); setMessage("");
    try { await campusEventCommand(user, "revokeOrganizationInvitation", { invitationId: invitation.id }); await loadMembers(); setMessage("Invitation revoked."); }
    catch (err) { setMessage(err instanceof Error ? err.message : "Could not revoke this invitation."); }
    finally { setSaving(false); }
  };

  const updateMember = async (memberId: string, role: string) => {
    if (!user || !org?.id) return;
    setSaving(true); setMessage("");
    try { await campusEventCommand(user, "updateOrganizationMemberRole", { organizationId: org.id, memberId, role }); await loadMembers(); setMessage("Member role updated."); }
    catch (err) { setMessage(err instanceof Error ? err.message : "Could not update this role."); }
    finally { setSaving(false); }
  };

  const removeMember = async (member: OrganizationMember) => {
    if (!user || !org?.id || !window.confirm(`Remove ${member.email || member.displayName || "this member"} from the organization?`)) return;
    setSaving(true); setMessage("");
    try { await campusEventCommand(user, "removeOrganizationMember", { organizationId: org.id, memberId: member.uid }); await loadMembers(); setMessage("Member removed."); }
    catch (err) { setMessage(err instanceof Error ? err.message : "Could not remove this member."); }
    finally { setSaving(false); }
  };

  if (loading) return <div className="org-empty">Loading organization…</div>;
  const editing = Boolean(org && !createMode);
  return <>
    <div className="org-page-head"><div><div className="org-eyebrow">Organization</div><h1>{editing ? "Organization profile" : "Set up an organization"}</h1><p>Manage separate clubs, chapters, departments, and their authorized Nexora team members.</p></div><div style={{ display: "flex", gap: 8 }}>{org && !createMode && <span className={`org-status org-status-${org.status === "verified" ? "published" : "pending_review"}`}>{org.status}</span>}{organizations.length > 0 && <button className="org-btn org-btn-secondary" onClick={() => setCreateMode((value) => !value)}>{createMode ? "Back to organization" : "+ Add organization"}</button>}</div></div>
    {message && <div className={`org-alert ${message.includes("Could") || message.includes("not ") || message.includes("cannot") ? "org-alert-error" : "org-alert-success"}`}>{message}</div>}
    {editing && org?.reviewNote && <div className="org-alert org-alert-error"><strong>Admin feedback:</strong> {org.reviewNote}</div>}
    <form key={createMode ? "new-organization" : org?.id} className="org-form" onSubmit={(event) => { event.preventDefault(); void save(event.currentTarget); }}><section className="org-form-section"><h2>Public identity</h2><p>Use the official college, club, student chapter, or technical-fest name.</p><div className="org-fields">
      <div className="org-field"><label>Name *</label><input name="name" required maxLength={140} defaultValue={editing ? org?.name : ""} disabled={editing && !canManage} /></div>
      <div className="org-field"><label>Organization type</label><select name="type" defaultValue={editing ? org?.type : "college_club"} disabled={editing && !canManage}><option value="college_club">College club</option><option value="student_chapter">Student chapter</option><option value="technical_fest">Technical fest</option><option value="college_department">College department</option><option value="other">Other</option></select></div>
      <div className="org-field"><label>Official website</label><input name="website" type="url" placeholder="https://" defaultValue={editing ? org?.website : ""} disabled={editing && !canManage} /></div>
      <div className="org-field"><label>Contact email *</label><input name="contactEmail" type="email" required defaultValue={editing ? org?.contactEmail : user?.email || ""} disabled={editing && !canManage} /></div>
      <div className="org-field org-field-full"><label>Description</label><textarea name="description" maxLength={1000} defaultValue={editing ? org?.description : ""} disabled={editing && !canManage} /></div>
    </div></section>{(!editing || canManage) && <div className="org-form-actions"><button disabled={saving} className="org-btn org-btn-primary">{saving ? "Saving…" : editing ? "Save organization" : "Create organization"}</button></div>}</form>

    {editing && <section className="org-section org-card"><div className="org-section-head"><div><h2>Organization team</h2><p>Roles are enforced by the server for every organizer action.</p></div><span className="org-status">{members.length} {members.length === 1 ? "member" : "members"}</span></div>
      {canManage && <form onSubmit={(event) => { event.preventDefault(); void inviteMember(event.currentTarget); }}><div className="org-fields" style={{ marginBottom: 18 }}><div className="org-field"><label>Existing Nexora account email</label><input name="email" type="email" required placeholder="member@example.com" /></div><div className="org-field"><label>Role</label><select name="role" defaultValue="event_manager">{MEMBER_ROLES.map((role) => <option key={role} value={role}>{roleLabel(role)}</option>)}</select></div></div><button disabled={saving} className="org-btn org-btn-primary">Invite member</button></form>}
      {invitations.length > 0 && <div className="org-table-wrap" style={{ marginTop: 18 }}><table className="org-table"><thead><tr><th>Pending invitation</th><th>Role</th><th>Actions</th></tr></thead><tbody>{invitations.map((invitation) => <tr key={invitation.id}><td><strong>{invitation.displayName || "Nexora user"}</strong><br/><span>{invitation.email}</span></td><td><span className="org-status org-status-pending_review">{roleLabel(invitation.role)}</span></td><td><button type="button" className="org-btn org-btn-danger" disabled={saving} onClick={() => void revokeInvitation(invitation)}>Revoke</button></td></tr>)}</tbody></table></div>}
      {membersLoading ? <div className="org-empty" style={{ marginTop: 18 }}>Loading members…</div> : <div className="org-table-wrap" style={{ marginTop: 18 }}><table className="org-table"><thead><tr><th>Member</th><th>Role</th><th>Actions</th></tr></thead><tbody>{members.map((member) => <tr key={member.uid}><td><strong>{member.displayName || (member.uid === user?.uid ? user.displayName : "") || "Nexora member"}</strong><br/><span style={{ color: "#738096" }}>{member.email || (member.uid === user?.uid ? user.email : "") || member.uid}</span></td><td>{canManage && member.role !== "owner" ? <select value={member.role} disabled={saving} onChange={(event) => void updateMember(member.uid, event.target.value)}>{MEMBER_ROLES.map((role) => <option key={role} value={role}>{roleLabel(role)}</option>)}</select> : <span className={`org-status org-status-${member.role === "owner" ? "published" : "draft"}`}>{roleLabel(member.role)}</span>}</td><td>{canManage && member.role !== "owner" ? <button type="button" className="org-btn org-btn-danger" disabled={saving} onClick={() => void removeMember(member)}>Remove</button> : "—"}</td></tr>)}</tbody></table></div>}
    </section>}
  </>;
}
