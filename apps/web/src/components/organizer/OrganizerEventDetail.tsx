"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import { QRCodeSVG } from "qrcode.react";
import { useAuth } from "@/lib/auth-context";
import { campusEventCommand, eventDate, eventModeLabel } from "@/lib/campus-events";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";

export function OrganizerEventDetail({ eventId }: { eventId: string }) {
  const { user } = useAuth();
  const router = useRouter();
  const { events, loading, refresh } = useOrganizerData();
  const [busy, setBusy] = useState("");
  const [message, setMessage] = useState("");
  const event = useMemo(() => events.find((item) => item.id === eventId), [events, eventId]);
  const publicUrl = event ? `https://tonexora.com/campus-events/${event.slug}` : "";

  const command = async (action: "submitEventForReview" | "setEventStatus", payload: Record<string, unknown> = {}) => {
    if (!user || !event) return;
    setBusy(action); setMessage("");
    try { await campusEventCommand(user, action, { eventId: event.id, ...payload }); await refresh(); setMessage(action === "submitEventForReview" ? "Submitted for Nexora review." : "Event status updated."); }
    catch (err) { setMessage(err instanceof Error ? err.message : "Action failed."); }
    finally { setBusy(""); }
  };

  const exportCsv = async () => {
    if (!user || !event) return;
    setBusy("export"); setMessage("");
    try {
      const result = await campusEventCommand<{ csv: string }>(user, "exportRegistrations", { eventId: event.id });
      const url = URL.createObjectURL(new Blob([result.csv], { type: "text/csv;charset=utf-8" }));
      const anchor = document.createElement("a"); anchor.href = url; anchor.download = `${event.slug}-registrations.csv`; anchor.click(); URL.revokeObjectURL(url);
    } catch (err) { setMessage(err instanceof Error ? err.message : "Could not export registrations."); }
    finally { setBusy(""); }
  };

  const cloneEvent = async () => {
    if (!user || !event) return;
    setBusy("clone"); setMessage("");
    try {
      const result = await campusEventCommand<{ event: { id: string } }>(user, "cloneEvent", { eventId: event.id });
      await refresh(); router.push(`/organizer/events/${result.event.id}/edit`);
    } catch (err) { setMessage(err instanceof Error ? err.message : "Could not duplicate this event."); }
    finally { setBusy(""); }
  };

  if (loading) return <div className="org-empty">Loading event…</div>;
  if (!event) return <div className="org-empty"><h3>Event not found</h3><Link href="/organizer/events" className="org-btn org-btn-primary">Back to events</Link></div>;
  const count = event.registrationMode === "team" ? event.teamCount : event.registrationCount;

  return <><div className="org-page-head"><div><div className="org-eyebrow">{event.organizationName}</div><h1>{event.title}</h1><p>{event.summary}</p></div><span className={`org-status org-status-${event.status}`}>{event.status.replaceAll("_", " ")}</span></div>
    {message && <div className={`org-alert ${message.includes("failed") || message.includes("required") ? "org-alert-error" : "org-alert-success"}`}>{message}</div>}
    {event.reviewNote && event.status === "draft" && <div className="org-alert org-alert-error"><strong>Changes requested by Nexora:</strong> {event.reviewNote}</div>}
    <div className="org-detail-grid"><div>
      <div className="org-grid org-grid-2"><div className="org-card org-stat"><span>Registrations</span><strong>{count}/{event.capacity}</strong><p>{event.registrationMode === "team" ? "Teams" : "Individuals"}</p></div><div className="org-card org-stat"><span>Event date</span><strong style={{ fontSize: 18 }}>{eventDate(event.eventStartAt, false)}</strong><p>{eventModeLabel(event.mode)} · {event.venue || "Location pending"}</p></div></div>
      <section className="org-section org-card"><h2>Event controls</h2><p>Lifecycle changes are recorded in the event audit history. Reopening restores the existing approved page.</p><div style={{ display: "flex", gap: 9, flexWrap: "wrap", marginTop: 17 }}>
        {event.status === "draft" && <><Link className="org-btn org-btn-secondary" href={`/organizer/events/${event.id}/edit`}>Edit draft</Link><button disabled={Boolean(busy)} className="org-btn org-btn-primary" onClick={() => void command("submitEventForReview")}>{busy ? "Working…" : "Submit for review"}</button></>}
        {event.status === "pending_review" && <Link className="org-btn org-btn-secondary" href={`/organizer/events/${event.id}/edit`}>Edit and return to draft</Link>}
        {event.status === "published" && <><button className="org-btn org-btn-secondary" onClick={() => void command("setEventStatus", { status: "registration_closed" })}>Close registration</button><button className="org-btn org-btn-danger" onClick={() => window.confirm("Cancel this public event? Registrations remain in the audit record.") && void command("setEventStatus", { status: "cancelled" })}>Cancel event</button></>}
        {event.status === "registration_closed" && <><button className="org-btn org-btn-secondary" onClick={() => void command("setEventStatus", { status: "published" })}>Reopen registration</button><button className="org-btn org-btn-primary" onClick={() => void command("setEventStatus", { status: "completed" })}>Mark completed</button><button className="org-btn org-btn-danger" onClick={() => window.confirm("Cancel this event? Registrations remain in the audit record.") && void command("setEventStatus", { status: "cancelled" })}>Cancel event</button></>}
        {event.status === "completed" && <button className="org-btn org-btn-ghost" onClick={() => void command("setEventStatus", { status: "archived" })}>Archive event</button>}
        {event.status === "cancelled" && <button className="org-btn org-btn-ghost" onClick={() => void command("setEventStatus", { status: "archived" })}>Archive event</button>}
        <Link className="org-btn org-btn-ghost" href={`/organizer/participants?event=${event.id}`}>View participants</Link><Link className="org-btn org-btn-ghost" href={`/organizer/activity?event=${event.id}`}>Audit history</Link><button disabled={busy === "export"} className="org-btn org-btn-ghost" onClick={() => void exportCsv()}>{busy === "export" ? "Exporting…" : "Export CSV"}</button><button disabled={busy === "clone"} className="org-btn org-btn-ghost" onClick={() => void cloneEvent()}>{busy === "clone" ? "Duplicating…" : "Duplicate event"}</button>
      </div></section>
      <section className="org-section org-card"><h2>Registration setup</h2><div className="org-grid org-grid-2" style={{ marginTop: 16 }}><div><p>Format</p><strong>{event.registrationMode === "team" ? `Teams of ${event.teamMin}–${event.teamMax}` : "Individual"}</strong></div><div><p>Registration closes</p><strong>{eventDate(event.registrationCloseAt)}</strong></div><div><p>Eligibility</p><strong>{event.eligibility || "Open eligibility"}</strong></div><div><p>Contact</p><strong>{event.contactEmail}</strong></div><div><p>Entry fee</p><strong>{event.paymentType === "upi_manual" ? `${new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR" }).format(event.feeAmountPaise / 100)} per participant` : "Free"}</strong></div>{event.paymentType === "upi_manual" && <div><p>Payment receiver</p><strong>{event.paymentPayeeName}</strong></div>}</div></section>
    </div><aside className="org-side-stack"><div className="org-card"><h3>Share registration</h3><p>Use the same Nexora link in WhatsApp, email, posters, and club pages.</p><div className="org-share"><QRCodeSVG value={publicUrl} size={190} level="M" /></div><div className="org-copy-row" style={{ marginTop: 10 }}><input readOnly value={publicUrl} /><button className="org-btn org-btn-secondary" onClick={() => void navigator.clipboard.writeText(publicUrl)}>Copy</button></div>{event.status === "published" && <a href={publicUrl} target="_blank" className="org-btn org-btn-primary" style={{ width: "100%", marginTop: 10 }}>Open public page ↗</a>}</div><div className="org-card"><h3>Review policy</h3><p>Only Nexora administrators can publish. Editing a submitted draft returns it to review.</p></div></aside></div>
  </>;
}
