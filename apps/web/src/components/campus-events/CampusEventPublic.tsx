"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { doc, getDoc } from "firebase/firestore";
import { QRCodeSVG } from "qrcode.react";
import { useAuth } from "@/lib/auth-context";
import { db } from "@/lib/firebase/client";
import {
  campusEventCommand,
  eventDate,
  eventModeLabel,
  getEventFields,
  getPublishedEventBySlug,
} from "@/lib/campus-events";
import type { CampusEvent, CampusEventField } from "@/lib/schemas";

function RegistrationField({ field }: { field: CampusEventField }) {
  const name = `field_${field.id}`;
  if (field.type === "long_text") return <div className="ce-field"><label>{field.label}{field.required ? " *" : ""}</label><textarea name={name} required={field.required} /></div>;
  if (field.type === "single_choice") return <div className="ce-field"><label>{field.label}{field.required ? " *" : ""}</label><select name={name} required={field.required}><option value="">Choose one</option>{field.options.map((option) => <option key={option}>{option}</option>)}</select></div>;
  if (field.type === "multiple_choice") return <fieldset className="ce-field" style={{ border: 0, padding: 0 }}><label>{field.label}{field.required ? " *" : ""}</label><div className="ce-choice">{field.options.map((option) => <label key={option}><input type="checkbox" name={name} value={option} />{option}</label>)}</div></fieldset>;
  if (field.type === "consent") return <div className="ce-choice"><label><input type="checkbox" name={name} value="accepted" required={field.required} />{field.label}{field.required ? " *" : ""}</label></div>;
  return <div className="ce-field"><label>{field.label}{field.required ? " *" : ""}</label><input name={name} required={field.required} /></div>;
}

export function CampusEventPublic({ slug }: { slug: string }) {
  const { user, loading: authLoading } = useAuth();
  const [event, setEvent] = useState<CampusEvent | null>(null);
  const [fields, setFields] = useState<CampusEventField[]>([]);
  const [loading, setLoading] = useState(true);
  const [teamAction, setTeamAction] = useState<"create" | "join">("create");
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [existingStatus, setExistingStatus] = useState("");
  const [paymentStatus, setPaymentStatus] = useState("");

  useEffect(() => {
    getPublishedEventBySlug(slug).then(async (found) => {
      setEvent(found);
      if (found?.id && found.status === "published") setFields(await getEventFields(found.id));
    }).catch(() => setEvent(null)).finally(() => setLoading(false));
  }, [slug]);

  useEffect(() => {
    if (!user || !event?.id) return;
    getDoc(doc(db, "campus_events", event.id, "registrations", user.uid)).then((snap) => {
      setExistingStatus(snap.exists() ? String(snap.data().status || "registered") : "");
      setPaymentStatus(snap.exists() ? String(snap.data().paymentStatus || "not_required") : "");
    }).catch(() => {});
  }, [user, event?.id]);

  const register = async (form: HTMLFormElement) => {
    if (!user || !event?.id) return;
    setBusy(true); setMessage(""); setError("");
    const data = new FormData(form);
    const answers: Record<string, unknown> = {};
    fields.forEach((field) => {
      const key = `field_${field.id}`;
      answers[field.id] = field.type === "multiple_choice" ? data.getAll(key).map(String) : field.type === "consent" ? data.get(key) === "accepted" : String(data.get(key) || "");
    });
    const payload = { eventId: event.id, name: data.get("name"), college: data.get("college"), phone: data.get("phone"), answers };
    try {
      if (event.registrationMode === "individual") {
        const result = await campusEventCommand<{ status: string }>(user, "registerIndividual", payload);
        setExistingStatus(result.status);
        setPaymentStatus(event.paymentType === "upi_manual" && result.status !== "waitlisted" ? "awaiting_reference" : "not_required");
        setMessage(result.status === "waitlisted" ? "You joined the waitlist. Do not pay unless a place opens." : event.paymentType === "upi_manual" ? "Your place is reserved. Complete the UPI payment below." : "Registration confirmed. This event is now in your Nexora tracker.");
      } else if (teamAction === "create") {
        const result = await campusEventCommand<{ status: string; inviteCode: string }>(user, "createTeam", { ...payload, teamName: data.get("teamName") });
        setExistingStatus(result.status); setPaymentStatus(event.paymentType === "upi_manual" && result.status !== "waitlisted" ? "awaiting_reference" : "not_required"); setMessage(`Team created. Share invite code ${result.inviteCode} with your teammates.${event.paymentType === "upi_manual" && result.status !== "waitlisted" ? " Complete your own payment below." : ""}`);
      } else {
        const result = await campusEventCommand<{ status: string }>(user, "joinTeam", { ...payload, inviteCode: data.get("inviteCode") });
        setExistingStatus(result.status); setPaymentStatus(event.paymentType === "upi_manual" && result.status !== "waitlisted" ? "awaiting_reference" : "not_required"); setMessage(result.status === "waitlisted" ? "You joined a waitlisted team. Do not pay unless the team is promoted." : event.paymentType === "upi_manual" ? "You joined the team. Complete your own payment below." : result.status === "confirmed" ? "Team registration confirmed and added to Track." : "You joined the team. Registration confirms when the minimum team size is reached.");
      }
    } catch (err) { setError(err instanceof Error ? err.message : "Registration could not be completed."); }
    finally { setBusy(false); }
  };

  const submitPayment = async (form: HTMLFormElement) => {
    if (!user || !event?.id) return;
    setBusy(true); setError(""); setMessage("");
    const transactionId = String(new FormData(form).get("transactionId") || "");
    try {
      await campusEventCommand(user, "submitPaymentReference", { eventId: event.id, transactionId });
      setPaymentStatus("pending_verification");
      setMessage("Payment reference submitted. The organizer will verify it against the school account.");
      form.reset();
    } catch (err) { setError(err instanceof Error ? err.message : "Could not submit the transaction ID."); }
    finally { setBusy(false); }
  };

  const upiUri = event?.paymentUpiId
    ? `upi://pay?pa=${encodeURIComponent(event.paymentUpiId)}&pn=${encodeURIComponent(event.paymentPayeeName)}&am=${(event.feeAmountPaise / 100).toFixed(2)}&cu=INR&tn=${encodeURIComponent(event.title)}`
    : "";

  if (loading) return <main className="ce-shell"><div className="ce-container"><div className="ce-empty">Loading event…</div></div></main>;
  if (!event) return <main className="ce-shell"><div className="ce-container"><div className="ce-empty"><h2>This event is not public.</h2><p>It may still be under review or registration may have ended.</p><Link className="ce-btn" href="/campus-events">Browse campus events</Link></div></div></main>;

  return <main className="ce-shell"><div className="ce-container"><Link href="/campus-events" className="ce-back">← All campus events</Link><div className="ce-detail"><div>
    <section className="ce-title"><div className="ce-kicker">Registration on Nexora · {event.category}</div><h1>{event.title}</h1><div className="ce-org">Organized by {event.organizationName}</div><p>{event.summary}</p><div className="ce-facts"><div className="ce-fact"><small>Event</small><strong>{eventDate(event.eventStartAt)}</strong></div><div className="ce-fact"><small>Registration closes</small><strong>{eventDate(event.registrationCloseAt)}</strong></div><div className="ce-fact"><small>Format</small><strong>{eventModeLabel(event.mode)} · {event.venue || "Details from organizer"}</strong></div><div className="ce-fact"><small>Registration</small><strong>{event.registrationMode === "team" ? `Teams of ${event.teamMin}–${event.teamMax}` : "Individual"}</strong></div><div className="ce-fact"><small>Entry fee</small><strong>{event.paymentType === "upi_manual" ? `${new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR" }).format(event.feeAmountPaise / 100)} per participant` : "Free"}</strong></div></div></section>
    <section className="ce-panel ce-copy" style={{ marginTop: 28 }}><h2>About the event</h2><p>{event.description}</p></section>
    <section className="ce-panel ce-copy"><h2>Eligibility</h2><p>{event.eligibility || "Open to eligible students. Contact the organizer for clarification."}</p></section>
    <section className="ce-panel ce-copy"><h2>Official rules</h2><p>{event.rules}</p><p style={{ fontSize: 11, color: "#6f7988" }}>This event is sponsored and administered by {event.organizationName}. Nexora provides registration infrastructure. Apple and Google are not sponsors or administrators of this event.</p></section>
  </div><aside className="ce-panel ce-register"><h2>Register for this event</h2><p>{event.paymentType === "upi_manual" ? `This event charges ${new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR" }).format(event.feeAmountPaise / 100)} per participant, paid directly to ${event.paymentPayeeName}.` : "Your registration will appear automatically in Nexora Track."}</p>
    {message && <div className="ce-message">{message}</div>}{error && <div className="ce-message ce-error">{error}</div>}
    {existingStatus && !message ? <div className="ce-message">You are already {existingStatus.replace("_", " ")} for this event.{paymentStatus === "pending_verification" ? " Your payment is awaiting organizer verification." : ""}</div> : null}
    {event.status !== "published" ? <div className="ce-message ce-error">Registration for this event is closed. The event page remains available for participants.</div> : !authLoading && !user ? <div className="ce-login"><p>Sign in with Google or your verified Nexora account to register.</p><Link className="ce-btn ce-btn-blue" href={`/login?next=${encodeURIComponent(`campus-events/${event.slug}`)}`}>Sign in to register</Link></div> : !existingStatus && user ? <form className="ce-form" onSubmit={(e) => { e.preventDefault(); void register(e.currentTarget); }}>
      {event.registrationMode === "team" && <div className="ce-form-tabs"><button type="button" className={teamAction === "create" ? "active" : ""} onClick={() => setTeamAction("create")}>Create a team</button><button type="button" className={teamAction === "join" ? "active" : ""} onClick={() => setTeamAction("join")}>Join with code</button></div>}
      {event.registrationMode === "team" && teamAction === "create" && <div className="ce-field"><label>Team name *</label><input name="teamName" required maxLength={120} /></div>}
      {event.registrationMode === "team" && teamAction === "join" && <div className="ce-field"><label>Invitation code *</label><input name="inviteCode" required maxLength={20} style={{ textTransform: "uppercase" }} /></div>}
      <div className="ce-field"><label>Full name *</label><input name="name" required defaultValue={user.displayName || ""} maxLength={100} /></div><div className="ce-field"><label>Email</label><input value={user.email || ""} disabled /></div><div className="ce-field"><label>College *</label><input name="college" required maxLength={160} /></div><div className="ce-field"><label>Phone</label><input name="phone" inputMode="tel" maxLength={30} /></div>
      {fields.map((field) => <RegistrationField field={field} key={field.id} />)}
      <button disabled={busy} className="ce-btn ce-btn-blue" type="submit">{busy ? "Registering…" : event.registrationMode === "team" ? teamAction === "create" ? "Create team registration" : "Join team" : "Confirm registration"}</button><div className="ce-trust">By registering, you consent to share these responses with {event.organizationName} for administering this event. Nexora does not process entry fees or prizes.</div>
    </form> : null}
    {event.paymentType === "upi_manual" && existingStatus && existingStatus !== "waitlisted" && existingStatus !== "cancelled" && ["awaiting_reference", "pending_verification", "verified"].includes(paymentStatus) && <section className="ce-payment">
      <h3>Pay {new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR" }).format(event.feeAmountPaise / 100)}</h3>
      <p>Pay directly to <strong>{event.paymentPayeeName}</strong>. Nexora does not receive the money.</p>
      {paymentStatus === "awaiting_reference" && <>
        <div className="ce-payment-qr">{event.paymentQrMode === "uploaded_qr" && event.paymentQrUrl ? <img src={event.paymentQrUrl} alt={`UPI QR for ${event.paymentPayeeName}`} /> : upiUri ? <QRCodeSVG value={upiUri} size={190} level="M" /> : null}</div>
        {upiUri && <a className="ce-btn ce-btn-blue" href={upiUri}>Open UPI app</a>}
        {event.paymentInstructions && <p>{event.paymentInstructions}</p>}
        <form className="ce-form" onSubmit={(e) => { e.preventDefault(); void submitPayment(e.currentTarget); }}><div className="ce-field"><label>UPI transaction ID *</label><input name="transactionId" required minLength={6} maxLength={50} autoComplete="off" placeholder="Enter the bank or UPI reference" /></div><button disabled={busy} className="ce-btn ce-btn-blue">Submit payment reference</button></form>
      </>}
      {paymentStatus === "pending_verification" && <div className="ce-message">Payment submitted — awaiting organizer verification.</div>}
      {paymentStatus === "verified" && <div className="ce-message">Payment verified by the organizer.</div>}
    </section>}
    <div className="ce-actions"><Link href="/track" className="ce-btn" style={{ width: "100%" }}>Open Nexora Track</Link></div>
  </aside></div></div></main>;
}
