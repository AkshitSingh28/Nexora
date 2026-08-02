"use client";

import { useEffect, useMemo, useState } from "react";
import { useSearchParams } from "next/navigation";
import { useAuth } from "@/lib/auth-context";
import { campusEventCommand, getEventRegistrations, getOrganizationMembers } from "@/lib/campus-events";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import type { CampusRegistration } from "@/lib/schemas";

const PAGE_SIZE = 50;
const STATUSES = ["all", "confirmed", "forming", "waitlisted", "checked_in", "no_show", "cancelled"];
const PAYMENT_STATUSES = ["all", "awaiting_reference", "pending_verification", "verified", "rejected", "not_required"];

function answerText(value: unknown) {
  if (Array.isArray(value)) return value.join(", ");
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value ?? "—");
}

export default function OrganizerParticipantsPage() {
  const params = useSearchParams();
  const { user } = useAuth();
  const { events, selectedOrganization, loading: eventsLoading } = useOrganizerData();
  const initial = params.get("event") || "";
  const [eventId, setEventId] = useState(initial);
  const [registrations, setRegistrations] = useState<CampusRegistration[]>([]);
  const [loading, setLoading] = useState(false);
  const [busy, setBusy] = useState("");
  const [message, setMessage] = useState("");
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("all");
  const [paymentFilter, setPaymentFilter] = useState("all");
  const [memberRole, setMemberRole] = useState("");
  const [page, setPage] = useState(1);
  const [expanded, setExpanded] = useState("");

  useEffect(() => {
    if (eventId && events.some((event) => event.id === eventId)) return;
    setEventId(events[0]?.id || "");
  }, [eventId, events]);

  const load = async () => {
    if (!eventId) { setRegistrations([]); return; }
    setLoading(true); setMessage("");
    try { setRegistrations(await getEventRegistrations(eventId)); }
    catch (error) { setRegistrations([]); setMessage(error instanceof Error ? error.message : "Could not load registrations."); }
    finally { setLoading(false); }
  };
  useEffect(() => { void load(); }, [eventId]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (!user || !selectedOrganization?.id) { setMemberRole(""); return; }
    getOrganizationMembers(selectedOrganization.id).then((members) => setMemberRole(members.find((member) => member.uid === user.uid)?.role || "")).catch(() => setMemberRole(""));
  }, [selectedOrganization?.id, user]);

  const filtered = useMemo(() => {
    const q = search.toLowerCase();
    return registrations.filter((registration) => (status === "all" || registration.status === status) && (paymentFilter === "all" || registration.paymentStatus === paymentFilter) && (!q || `${registration.name} ${registration.email} ${registration.college} ${registration.status} ${registration.paymentStatus} ${registration.paymentTransactionId} ${registration.teamId || ""}`.toLowerCase().includes(q)));
  }, [registrations, search, status, paymentFilter]);
  useEffect(() => { setPage(1); }, [search, status, paymentFilter, eventId]);
  const shown = filtered.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);
  const pages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const event = events.find((item) => item.id === eventId);
  const confirmed = registrations.filter((registration) => ["confirmed", "checked_in", "no_show"].includes(registration.status)).length;
  const waitlisted = registrations.filter((registration) => registration.status === "waitlisted").length;
  const checkedIn = registrations.filter((registration) => registration.status === "checked_in").length;
  const paymentPending = registrations.filter((registration) => ["awaiting_reference", "pending_verification"].includes(registration.paymentStatus)).length;
  const canVerifyPayments = ["owner", "admin", "event_manager"].includes(memberRole);

  const setRegistrationStatus = async (registration: CampusRegistration, nextStatus: "confirmed" | "checked_in" | "no_show" | "cancelled") => {
    if (!user || !eventId || !registration.id) return;
    if (nextStatus === "cancelled" && !window.confirm(registration.role === "leader" ? "Cancelling a team leader withdraws the whole team. Continue?" : "Cancel this registration? An eligible waitlisted place may be promoted automatically.")) return;
    setBusy(registration.id); setMessage("");
    try {
      const result = await campusEventCommand<{ promoted?: boolean }>(user, "setRegistrationStatus", { eventId, registrationId: registration.id, status: nextStatus, reason: nextStatus === "cancelled" ? "Cancelled by organization" : "" });
      await load();
      setMessage(nextStatus === "cancelled" && result.promoted ? "Registration cancelled and the next waitlisted place was promoted." : `Registration marked ${nextStatus.replaceAll("_", " ")}.`);
    } catch (error) { setMessage(error instanceof Error ? error.message : "Could not update this registration."); }
    finally { setBusy(""); }
  };

  const setPaymentVerification = async (registration: CampusRegistration, paymentStatus: "verified" | "rejected") => {
    if (!user || !eventId || !registration.id) return;
    let reason = "";
    if (paymentStatus === "rejected") {
      const warning = registration.role === "leader" ? "Rejecting the team leader’s payment withdraws the entire team. Enter a reason:" : "Enter a payment rejection reason:";
      const entered = window.prompt(warning);
      if (entered === null) return;
      reason = entered.trim();
    }
    setBusy(`payment-${registration.id}`); setMessage("");
    try {
      await campusEventCommand(user, "setPaymentStatus", { eventId, registrationId: registration.id, paymentStatus, reason });
      await load();
      setMessage(`Payment marked ${paymentStatus}.`);
    } catch (error) { setMessage(error instanceof Error ? error.message : "Could not update payment."); }
    finally { setBusy(""); }
  };

  const promote = async () => {
    if (!user || !eventId) return;
    setBusy("promote"); setMessage("");
    try { await campusEventCommand(user, "promoteWaitlist", { eventId }); await load(); setMessage("The oldest eligible waitlisted place was promoted."); }
    catch (error) { setMessage(error instanceof Error ? error.message : "Could not promote the waitlist."); }
    finally { setBusy(""); }
  };

  return <><div className="org-page-head"><div><div className="org-eyebrow">Participants</div><h1>Registration directory</h1><p>Operate registrations, attendance, teams, and waitlists without editing participant data directly.</p></div>{event && waitlisted > 0 && <button disabled={Boolean(busy)} className="org-btn org-btn-secondary" onClick={() => void promote()}>{busy === "promote" ? "Promoting…" : "Promote waitlist"}</button>}</div>
    {message && <div className={`org-alert ${message.includes("Could") || message.includes("no open") || message.includes("not ") ? "org-alert-error" : "org-alert-success"}`}>{message}</div>}
    <div className="org-grid" style={{ marginBottom: 16 }}><div className="org-card org-stat"><span>Active participants</span><strong>{confirmed}</strong><p>Confirmed, checked in, or marked absent</p></div><div className="org-card org-stat"><span>Waitlisted people</span><strong>{waitlisted}</strong><p>{event?.registrationMode === "team" ? "People across waitlisted teams" : "Individual registrations"}</p></div><div className="org-card org-stat"><span>Checked in</span><strong>{checkedIn}</strong><p>Attendance recorded by your team</p></div><div className="org-card org-stat"><span>Payment pending</span><strong>{paymentPending}</strong><p>Awaiting a reference or organizer verification</p></div></div>
    <div className="org-card" style={{ marginBottom: 16 }}><div className="org-fields"><div className="org-field"><label>Event</label><select value={eventId} onChange={(event) => setEventId(event.target.value)} disabled={eventsLoading}>{events.map((item) => <option value={item.id} key={item.id}>{item.title}</option>)}</select></div><div className="org-field"><label>Search</label><input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Name, email, transaction ID or team" /></div><div className="org-field"><label>Registration status</label><select value={status} onChange={(event) => setStatus(event.target.value)}>{STATUSES.map((value) => <option key={value} value={value}>{value.replaceAll("_", " ")}</option>)}</select></div><div className="org-field"><label>Payment status</label><select value={paymentFilter} onChange={(event) => setPaymentFilter(event.target.value)}>{PAYMENT_STATUSES.map((value) => <option key={value} value={value}>{value.replaceAll("_", " ")}</option>)}</select></div><div className="org-field"><label>Capacity units</label><input readOnly value={event ? `${event.registrationMode === "team" ? event.teamCount : event.registrationCount} / ${event.capacity} ${event.registrationMode === "team" ? "teams" : "people"}` : "No event"} /></div></div></div>
    {!event ? <div className="org-empty"><h3>No event selected</h3><p>Create an event before collecting registrations.</p></div> : loading ? <div className="org-empty">Loading registrations…</div> : <><div className="org-table-wrap"><table className="org-table"><thead><tr><th>Participant</th><th>College / phone</th><th>Registration</th><th>Payment</th><th>Team</th><th>Actions</th></tr></thead><tbody>{shown.length === 0 ? <tr><td colSpan={6}>No registrations match this view.</td></tr> : shown.map((registration) => <tr key={registration.id}><td><strong>{registration.name}</strong><br/><span style={{ color: "#738096" }}>{registration.email}</span>{Object.keys(registration.answers).length > 0 && <><br/><button type="button" className="org-btn org-btn-ghost" style={{ marginTop: 7, padding: "6px 9px" }} onClick={() => setExpanded(expanded === registration.id ? "" : registration.id || "")}>{expanded === registration.id ? "Hide answers" : "View answers"}</button>{expanded === registration.id && <div style={{ marginTop: 8 }}>{Object.entries(registration.answers).map(([key, value]) => <div key={key}><small>{key.replaceAll("_", " ")}: {answerText(value)}</small></div>)}</div>}</>}</td><td>{registration.college || "—"}<br/><span style={{ color: "#738096" }}>{registration.phone || "No phone"}</span></td><td><span className={`org-status org-status-${registration.status}`}>{registration.status.replaceAll("_", " ")}</span></td><td><span className={`org-status org-status-${registration.paymentStatus}`}>{registration.paymentStatus.replaceAll("_", " ")}</span>{registration.paymentTransactionId && <><br/><button className="org-btn org-btn-ghost" style={{ marginTop: 6, padding: "5px 8px" }} onClick={() => void navigator.clipboard.writeText(registration.paymentTransactionId)}>Copy {registration.paymentTransactionId}</button></>}</td><td>{registration.teamId ? <><span>{registration.role || "member"}</span><br/><small className="org-muted">{registration.teamId}</small></> : "Individual"}</td><td><div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>{canVerifyPayments && registration.paymentStatus === "pending_verification" && <><button disabled={busy === `payment-${registration.id}`} className="org-btn org-btn-primary" onClick={() => void setPaymentVerification(registration, "verified")}>Verify payment</button><button disabled={busy === `payment-${registration.id}`} className="org-btn org-btn-danger" onClick={() => void setPaymentVerification(registration, "rejected")}>Reject payment</button></>}{["confirmed", "no_show"].includes(registration.status) && <button disabled={busy === registration.id || (event.paymentType === "upi_manual" && registration.paymentStatus !== "verified")} className="org-btn org-btn-secondary" onClick={() => void setRegistrationStatus(registration, "checked_in")}>Check in</button>}{["confirmed", "checked_in"].includes(registration.status) && <button disabled={busy === registration.id} className="org-btn org-btn-ghost" onClick={() => void setRegistrationStatus(registration, "no_show")}>No-show</button>}{["checked_in", "no_show"].includes(registration.status) && <button disabled={busy === registration.id} className="org-btn org-btn-ghost" onClick={() => void setRegistrationStatus(registration, "confirmed")}>Undo attendance</button>}{registration.status !== "cancelled" && <button disabled={busy === registration.id} className="org-btn org-btn-danger" onClick={() => void setRegistrationStatus(registration, "cancelled")}>Cancel</button>}</div></td></tr>)}</tbody></table></div>{pages > 1 && <div style={{ display: "flex", alignItems: "center", justifyContent: "flex-end", gap: 10, marginTop: 14 }}><button className="org-btn org-btn-ghost" disabled={page === 1} onClick={() => setPage((value) => value - 1)}>Previous</button><span style={{ color: "#8f9bad", fontSize: 12 }}>Page {page} of {pages}</span><button className="org-btn org-btn-ghost" disabled={page === pages} onClick={() => setPage((value) => value + 1)}>Next</button></div>}</>}
  </>;
}
