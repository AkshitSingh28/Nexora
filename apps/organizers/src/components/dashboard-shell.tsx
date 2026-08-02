"use client";

import {
  ArrowRight, Bell, CalendarDays, CheckCircle2, ChevronDown, ExternalLink, Globe2, LayoutDashboard,
  LogOut, Menu, Plus, RefreshCw, Search, Settings, UsersRound, X
} from "lucide-react";
import { useCallback, useEffect, useState, type FormEvent } from "react";
import { Brand } from "@/components/brand";
import { useAuth } from "@/components/auth-provider";
import { useOrganizerData } from "@/components/organizer-data-provider";
import {
  allowedStatusTransitions, eventDate, eventModeLabel, getEventAuditLogs, getEventFields,
  getEventRegistrations, publicEventUrl, toMillis
} from "@/lib/campus-events";
import {
  EVENT_STATUS_LABELS, ORGANIZATION_ROLE_LABELS, PAYMENT_STATUS_LABELS, REGISTRATION_STATUS_LABELS,
  type CampusEvent, type CampusEventAuditLog, type CampusEventField, type CampusRegistration
} from "@/lib/schemas";

type Panel = "Overview" | "Events" | "Participants" | "Activity" | "Organization" | "Team & access" | "Settings";

const nav: { label: Panel; icon: typeof LayoutDashboard; group: "OPERATE" | "WORKSPACE" }[] = [
  { label: "Overview", icon: LayoutDashboard, group: "OPERATE" },
  { label: "Events", icon: CalendarDays, group: "OPERATE" },
  { label: "Participants", icon: UsersRound, group: "OPERATE" },
  { label: "Activity", icon: CheckCircle2, group: "OPERATE" },
  { label: "Organization", icon: Globe2, group: "WORKSPACE" },
  { label: "Team & access", icon: UsersRound, group: "WORKSPACE" },
  { label: "Settings", icon: Settings, group: "WORKSPACE" }
];

const EDITABLE_STATES: CampusEvent["status"][] = ["draft", "pending_review"];

function formValue(form: FormData, name: string) {
  return String(form.get(name) || "").trim();
}

function initials(value: string) {
  return value.split(/\s+/).filter(Boolean).slice(0, 2).map(part => part[0]?.toUpperCase()).join("") || "NA";
}

function Heading({ eyebrow, title, copy, action, onAction }: { eyebrow: string; title: string; copy: string; action?: string; onAction?: () => void }) {
  return <div className="console-heading"><div><p>{eyebrow}</p><h1>{title}</h1><span>{copy}</span></div>{action && onAction ? <button className="console-primary" onClick={onAction}><Plus size={17} /> {action}</button> : null}</div>;
}

function QuickForm({ title, fields, submitLabel, onSubmit, onClose }: {
  title: string;
  fields: { name: string; label: string; type?: string; placeholder?: string; options?: { value: string; label: string }[]; required?: boolean }[];
  submitLabel: string;
  onSubmit: (data: FormData) => Promise<unknown>;
  onClose: () => void;
}) {
  const [busy, setBusy] = useState(false);
  const submit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setBusy(true);
    try { await onSubmit(new FormData(event.currentTarget)); onClose(); }
    finally { setBusy(false); }
  };
  return <section className="console-card quick-form"><div className="quick-form-head"><div><p>ADD TO WORKSPACE</p><h2>{title}</h2></div><button onClick={onClose} aria-label="Close form"><X size={17} /></button></div><form onSubmit={submit}>{fields.map(field => <label key={field.name}><span>{field.label}</span>{field.options ? <select name={field.name} required={field.required} defaultValue={field.options[0]?.value}>{field.options.map(option => <option key={option.value} value={option.value}>{option.label}</option>)}</select> : <input name={field.name} type={field.type || "text"} placeholder={field.placeholder} required={field.required} />}</label>)}<button className="console-primary" disabled={busy}>{busy ? "Saving…" : submitLabel}</button></form></section>;
}

/* ---------------------------------------------------------------- onboarding */

function CreateOrganization() {
  const { run, busy, error } = useOrganizerData();
  const create = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    await run("createOrganization", {
      name: formValue(data, "name"),
      type: formValue(data, "type"),
      description: formValue(data, "description"),
      website: formValue(data, "website"),
      contactEmail: formValue(data, "contactEmail")
    });
  };
  return <div className="console-content"><Heading eyebrow="GET STARTED" title="Create your organisation" copy="Your organisation is the verified identity that campus events are published under." />
    <section className="console-card settings-card"><form onSubmit={create}>
      <label><span>Organisation name *</span><input name="name" required placeholder="e.g. PES University Coding Club" /></label>
      <label><span>Type</span><select name="type" defaultValue="college_club">{[["college_club", "College club"], ["student_chapter", "Student chapter"], ["technical_fest", "Technical fest"], ["college_department", "College department"], ["other", "Other"]].map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></label>
      <label><span>Official website</span><input name="website" type="url" placeholder="https://…" /></label>
      <label><span>Contact email *</span><input name="contactEmail" type="email" required /></label>
      <label className="full"><span>Description</span><textarea name="description" placeholder="What your organisation does and who it serves." /></label>
      {error && <p className="form-error">{error}</p>}
      <button className="console-primary" disabled={busy}>{busy ? "Creating…" : "Create organisation"}</button>
    </form></section>
  </div>;
}

/* ---------------------------------------------------------------- overview */

function Overview({ navigate }: { navigate: (panel: Panel) => void }) {
  const { events, members, selectedOrganization } = useOrganizerData();
  const registrations = events.reduce((sum, event) => sum + (event.registrationCount || 0), 0);
  const published = events.filter(event => event.status === "published").length;
  const inProgress = events.filter(event => event.status === "draft" || event.status === "pending_review").length;
  const upcoming = [...events]
    .filter(event => ["published", "registration_closed"].includes(event.status))
    .sort((a, b) => (a.eventStartAt || "").localeCompare(b.eventStartAt || ""))[0];
  const capacity = events.filter(event => event.status === "published").reduce((sum, event) => sum + (event.capacity || 0), 0);
  const fill = capacity ? Math.min(100, Math.round((registrations / capacity) * 100)) : 0;

  return <>
    <Heading eyebrow="ORGANISER OVERVIEW" title={selectedOrganization?.name || "Your workspace"} copy="Live figures from your published campus events and their registrations." action="Create event" onAction={() => navigate("Events")} />
    <div className="console-metrics">
      {[
        { label: "Registrations", value: registrations, note: "Across all your events", panel: "Participants" as Panel },
        { label: "Published events", value: published, note: `${events.length} total`, panel: "Events" as Panel },
        { label: "Draft or in review", value: inProgress, note: "Not visible to students", panel: "Events" as Panel },
        { label: "Team members", value: members.length, note: "Role-based access", panel: "Team & access" as Panel }
      ].map(metric => <button key={metric.label} onClick={() => navigate(metric.panel)}><span>{metric.label}<ArrowRight size={13} /></span><strong>{metric.value}</strong><small>{metric.note}</small></button>)}
    </div>
    <div className="overview-layout">
      <article className="console-card program-card">
        <div className="console-card-head"><div><p><i /> {upcoming ? EVENT_STATUS_LABELS[upcoming.status] : "NO LIVE EVENT"}</p><h2>{upcoming?.title || "Create your first event"}</h2></div><button onClick={() => navigate("Events")}>Manage <ArrowRight size={14} /></button></div>
        {upcoming ? <>
          <div className="program-facts"><span><CalendarDays size={15} /> Starts {eventDate(upcoming.eventStartAt, false)}</span><span><UsersRound size={15} /> {upcoming.registrationCount} of {upcoming.capacity} registered</span><span><Globe2 size={15} /> {eventModeLabel(upcoming.mode)}</span></div>
          <div className="funnel-track"><div style={{ width: "100%" }} /><div style={{ width: `${upcoming.capacity ? Math.min(100, Math.round((upcoming.registrationCount / upcoming.capacity) * 100)) : 0}%` }} /></div>
          <a className="inline-action" href={publicEventUrl(upcoming.slug)} target="_blank" rel="noreferrer">View the public registration page <ExternalLink size={14} /></a>
        </> : <p className="empty-copy">Create an event, submit it for review, and it appears for students on Nexora once approved.</p>}
      </article>
      <article className="console-card review-card">
        <div className="console-card-head"><div><p>CAPACITY</p><h2>Seats filled</h2></div></div>
        <div className="review-ring" style={{ background: `conic-gradient(#2b68ff ${fill * 3.6}deg, #24242c 0)` }}><div><strong>{fill}%</strong><span>of {capacity || 0} seats</span></div></div>
        <button className="inline-action" onClick={() => navigate("Participants")}>Manage registrations <ArrowRight size={14} /></button>
      </article>
      <article className="console-card activity-panel">
        <div className="console-card-head"><div><p>ORGANISATION</p><h2>Verification status</h2></div></div>
        <div className="activity-row"><span className={selectedOrganization?.status === "verified" ? "green" : "violet"}>{selectedOrganization?.status === "verified" ? "✓" : "…"}</span><p>{selectedOrganization?.status === "verified" ? "Verified organisation" : selectedOrganization?.status === "rejected" ? "Changes requested" : "Pending verification"}<small>{selectedOrganization?.reviewNote || "Nexora reviews organisations before events go live."}</small></p></div>
        <div className="activity-row"><span className="green">✓</span><p>Connected to Nexora campus events<small>Published events reach students on the app and website.</small></p></div>
      </article>
    </div>
  </>;
}

/* ---------------------------------------------------------------- events */

function EventEditor({ event, close }: { event: CampusEvent; close: () => void }) {
  const { run, busy } = useOrganizerData();
  const [fields, setFields] = useState<CampusEventField[]>([]);
  const [paymentType, setPaymentType] = useState(event.paymentType);

  useEffect(() => { void getEventFields(event.id!).then(setFields).catch(() => setFields([])); }, [event.id]);

  const save = async (formEvent: FormEvent<HTMLFormElement>) => {
    formEvent.preventDefault();
    const data = new FormData(formEvent.currentTarget);
    const result = await run("updateEvent", {
      eventId: event.id,
      title: formValue(data, "title"),
      summary: formValue(data, "summary"),
      description: formValue(data, "description"),
      category: formValue(data, "category"),
      mode: formValue(data, "mode"),
      venue: formValue(data, "venue"),
      eligibility: formValue(data, "eligibility"),
      rules: formValue(data, "rules"),
      contactEmail: formValue(data, "contactEmail"),
      website: formValue(data, "website"),
      registrationMode: formValue(data, "registrationMode"),
      registrationOpenAt: formValue(data, "registrationOpenAt"),
      registrationCloseAt: formValue(data, "registrationCloseAt"),
      eventStartAt: formValue(data, "eventStartAt"),
      eventEndAt: formValue(data, "eventEndAt"),
      capacity: Number(formValue(data, "capacity")) || 1,
      teamMin: Number(formValue(data, "teamMin")) || 1,
      teamMax: Number(formValue(data, "teamMax")) || 1,
      paymentType: formValue(data, "paymentType"),
      feeAmountPaise: Math.round((Number(formValue(data, "feeAmount")) || 0) * 100),
      paymentPayeeName: formValue(data, "paymentPayeeName"),
      paymentUpiId: formValue(data, "paymentUpiId"),
      paymentQrMode: "generated_upi",
      paymentInstructions: formValue(data, "paymentInstructions"),
      paymentAuthorizationAccepted: data.get("paymentAuthorizationAccepted") === "yes",
      formFields: fields.map((field, order) => ({ ...field, order }))
    });
    if (result) close();
  };

  const addField = (data: FormData) => {
    const label = formValue(data, "label");
    if (!label || fields.length >= 15) return Promise.resolve();
    setFields(current => [...current, {
      id: `field-${Date.now().toString(36)}`,
      label,
      type: formValue(data, "type") as CampusEventField["type"],
      required: formValue(data, "required") === "yes",
      options: formValue(data, "options").split(",").map(value => value.trim()).filter(Boolean),
      order: current.length
    }]);
    return Promise.resolve();
  };

  return <section className="console-card event-editor">
    <div className="quick-form-head"><div><p>EVENT BUILDER</p><h2>Edit {event.title}</h2></div><button onClick={close} aria-label="Close editor"><X size={17} /></button></div>
    <form onSubmit={save} className="event-form-grid">
      <label><span>Event title *</span><input name="title" defaultValue={event.title} required /></label>
      <label><span>Category</span><select name="category" defaultValue={event.category}>{["Competition", "Hackathon", "Workshop", "Ideathon", "Conference", "Other"].map(value => <option key={value}>{value}</option>)}</select></label>
      <label><span>Format</span><select name="mode" defaultValue={event.mode}><option value="in_person">In person</option><option value="online">Online</option><option value="hybrid">Hybrid</option></select></label>
      <label><span>Venue or online location</span><input name="venue" defaultValue={event.venue} /></label>
      <label className="full"><span>Short summary *</span><input name="summary" defaultValue={event.summary} required /></label>
      <label className="full"><span>Description *</span><textarea name="description" defaultValue={event.description} required /></label>
      <label><span>Official website</span><input name="website" type="url" defaultValue={event.website} /></label>
      <label><span>Contact email *</span><input name="contactEmail" type="email" defaultValue={event.contactEmail} required /></label>
      <label><span>Eligibility</span><input name="eligibility" defaultValue={event.eligibility} /></label>
      <label className="full"><span>Official rules *</span><textarea name="rules" defaultValue={event.rules} required /></label>
      <label><span>Registration format</span><select name="registrationMode" defaultValue={event.registrationMode}><option value="individual">Individual</option><option value="team">Team</option></select></label>
      <label><span>Capacity</span><input name="capacity" type="number" min="1" max="10000" defaultValue={event.capacity} /></label>
      <label><span>Registration opens</span><input name="registrationOpenAt" type="datetime-local" defaultValue={event.registrationOpenAt} /></label>
      <label><span>Registration closes *</span><input name="registrationCloseAt" type="datetime-local" defaultValue={event.registrationCloseAt} required /></label>
      <label><span>Event starts *</span><input name="eventStartAt" type="datetime-local" defaultValue={event.eventStartAt} required /></label>
      <label><span>Event ends</span><input name="eventEndAt" type="datetime-local" defaultValue={event.eventEndAt} /></label>
      <label><span>Minimum team size</span><input name="teamMin" type="number" min="1" max="20" defaultValue={event.teamMin} /></label>
      <label><span>Maximum team size</span><input name="teamMax" type="number" min="1" max="20" defaultValue={event.teamMax} /></label>
      <label><span>Event payment</span><select name="paymentType" defaultValue={event.paymentType} onChange={e => setPaymentType(e.target.value as CampusEvent["paymentType"])}><option value="free">Free</option><option value="upi_manual">UPI manual</option></select></label>
      {paymentType === "upi_manual" && <>
        <label><span>Fee per participant (₹) *</span><input name="feeAmount" type="number" min="0" step="1" defaultValue={event.feeAmountPaise / 100} /></label>
        <label><span>Payment receiver *</span><input name="paymentPayeeName" defaultValue={event.paymentPayeeName} /></label>
        <label><span>Organisation UPI ID *</span><input name="paymentUpiId" defaultValue={event.paymentUpiId} placeholder="name@bank" /></label>
        <label className="full"><span>Payment instructions</span><textarea name="paymentInstructions" defaultValue={event.paymentInstructions} /></label>
        <label className="full checkbox-label"><input name="paymentAuthorizationAccepted" value="yes" type="checkbox" defaultChecked={event.paymentAuthorizationAccepted} /> I am authorised to use this organisation payment account.</label>
      </>}
      <button className="console-primary" disabled={busy}>{busy ? "Saving…" : "Save event"}</button>
    </form>
    <div className="custom-fields">
      <div><h3>Registration questions</h3><span>{fields.length}/15 custom questions · saved with the event</span></div>
      {fields.map(field => <div className="field-row" key={field.id}><strong>{field.label}</strong><span>{field.type.replace(/_/g, " ")}{field.required ? " · Required" : ""}</span><button onClick={() => setFields(current => current.filter(row => row.id !== field.id))}>Remove</button></div>)}
      <QuickForm title="Add registration question" submitLabel="Add question" onSubmit={addField} onClose={() => undefined} fields={[
        { name: "label", label: "Question", required: true },
        { name: "type", label: "Type", options: [{ value: "text", label: "Short text" }, { value: "long_text", label: "Long text" }, { value: "single_choice", label: "Single choice" }, { value: "multiple_choice", label: "Multiple choice" }, { value: "consent", label: "Consent" }] },
        { name: "options", label: "Choices (comma separated)" },
        { name: "required", label: "Required", options: [{ value: "no", label: "No" }, { value: "yes", label: "Yes" }] }
      ]} />
    </div>
  </section>;
}

function EventsPanel({ navigate }: { navigate: (panel: Panel) => void }) {
  const { events, selectedOrganizationId, run, busy } = useOrganizerData();
  const [creating, setCreating] = useState(false);
  const [editing, setEditing] = useState<string | null>(null);
  const [filter, setFilter] = useState<"All" | CampusEvent["status"]>("All");

  const create = (data: FormData) => run("createEvent", {
    organizationId: selectedOrganizationId,
    title: formValue(data, "title"),
    summary: formValue(data, "summary"),
    description: formValue(data, "summary"),
    category: formValue(data, "category"),
    registrationCloseAt: formValue(data, "registrationCloseAt"),
    eventStartAt: formValue(data, "eventStartAt"),
    contactEmail: formValue(data, "contactEmail")
  });

  const exportCsv = async (event: CampusEvent) => {
    const result = await run<{ csv: string }>("exportRegistrations", { eventId: event.id }, { refresh: false });
    if (!result?.csv) return;
    const url = URL.createObjectURL(new Blob([result.csv], { type: "text/csv;charset=utf-8" }));
    const anchor = document.createElement("a");
    anchor.href = url;
    anchor.download = `${event.slug}-registrations.csv`;
    anchor.click();
    URL.revokeObjectURL(url);
  };

  const shown = filter === "All" ? events : events.filter(event => event.status === filter);
  const edited = events.find(event => event.id === editing);

  return <>
    <Heading eyebrow="EVENT OPERATIONS" title="Events" copy="Create campus events, move them through review, and publish them to students." action="Create event" onAction={() => setCreating(true)} />
    {creating && <QuickForm title="Create event draft" submitLabel="Create draft" onSubmit={create} onClose={() => setCreating(false)} fields={[
      { name: "title", label: "Event title", required: true },
      { name: "summary", label: "Short summary", required: true },
      { name: "category", label: "Category", options: ["Competition", "Hackathon", "Workshop", "Ideathon", "Conference", "Other"].map(value => ({ value, label: value })) },
      { name: "contactEmail", label: "Contact email", type: "email", required: true },
      { name: "registrationCloseAt", label: "Registration closes", type: "datetime-local", required: true },
      { name: "eventStartAt", label: "Event starts", type: "datetime-local", required: true }
    ]} />}
    {edited && <EventEditor event={edited} close={() => setEditing(null)} />}
    <div className="filter-row">{(["All", "draft", "pending_review", "published", "registration_closed", "completed"] as const).map(value => <button className={filter === value ? "active" : ""} key={value} onClick={() => setFilter(value)}>{value === "All" ? "All" : EVENT_STATUS_LABELS[value]}</button>)}</div>
    <div className="module-list">
      {shown.length === 0 && <p className="empty-copy">No events in this view yet.</p>}
      {shown.map(event => <article className="console-card event-row" key={event.id}>
        <div>
          <small>{EVENT_STATUS_LABELS[event.status]}</small>
          <h2>{event.title}</h2>
          <p>{event.category} · {eventModeLabel(event.mode)} · {event.registrationCount}/{event.capacity} registrations · Starts {eventDate(event.eventStartAt, false)}</p>
          {event.reviewNote && <em>Review note: {event.reviewNote}</em>}
        </div>
        <div className="event-actions">
          {EDITABLE_STATES.includes(event.status)
            ? <button onClick={() => setEditing(event.id!)}>Edit</button>
            : <button disabled title="Published events are locked for editing">Edit</button>}
          {event.status === "draft" && <button disabled={busy} onClick={() => void run("submitEventForReview", { eventId: event.id })}>Submit for review</button>}
          {allowedStatusTransitions(event.status).map(next => <button key={next} disabled={busy} onClick={() => void run("setEventStatus", { eventId: event.id, status: next })}>{next === "registration_closed" ? "Close registration" : next === "published" ? "Reopen" : next === "completed" ? "Mark completed" : next === "archived" ? "Archive" : "Cancel"}</button>)}
          <button onClick={() => navigate("Participants")}>Participants</button>
          <button disabled={busy} onClick={() => void exportCsv(event)}>Export CSV</button>
          <button disabled={busy} onClick={() => void run("cloneEvent", { eventId: event.id })}>Duplicate</button>
          {["published", "registration_closed", "completed"].includes(event.status) && <a href={publicEventUrl(event.slug)} target="_blank" rel="noreferrer">Public page <ExternalLink size={12} /></a>}
        </div>
      </article>)}
    </div>
  </>;
}

/* ---------------------------------------------------------------- participants */

/** Loads registrations for one event. `key` tracks which request the held data belongs to, so
 *  "loading" is derived rather than set synchronously inside the effect. */
function useEventRegistrations(eventId: string, version: number) {
  const key = `${eventId}:${version}`;
  const [state, setState] = useState<{ key: string; registrations: CampusRegistration[] }>({ key: "", registrations: [] });
  useEffect(() => {
    let cancelled = false;
    void (eventId ? getEventRegistrations(eventId) : Promise.resolve([] as CampusRegistration[]))
      .then(rows => { if (!cancelled) setState({ key, registrations: rows }); })
      .catch(() => { if (!cancelled) setState({ key, registrations: [] }); });
    return () => { cancelled = true; };
  }, [eventId, key]);
  return { registrations: state.key === key ? state.registrations : [], loading: state.key !== key };
}

function ParticipantsPanel() {
  const { events, run, busy } = useOrganizerData();
  const [chosenEventId, setChosenEventId] = useState("");
  const [version, setVersion] = useState(0);
  const [query, setQuery] = useState("");
  const [status, setStatus] = useState("All");
  const [payment, setPayment] = useState("All");

  // Derived so the selection stays valid as events load, without syncing state in an effect.
  const eventId = events.some(item => item.id === chosenEventId) ? chosenEventId : events[0]?.id || "";
  const event = events.find(item => item.id === eventId);
  const { registrations, loading } = useEventRegistrations(eventId, version);
  const reload = useCallback(() => setVersion(current => current + 1), []);

  const act = async (action: "setRegistrationStatus" | "setPaymentStatus" | "promoteWaitlist", payload: Record<string, unknown>) => {
    const result = await run(action, { eventId, ...payload });
    if (result) reload();
  };

  const rows = registrations.filter(row =>
    (status === "All" || row.status === status) &&
    (payment === "All" || row.paymentStatus === payment) &&
    `${row.name} ${row.email} ${row.college} ${row.teamId || ""} ${row.paymentTransactionId}`.toLowerCase().includes(query.toLowerCase())
  );

  const count = (predicate: (row: CampusRegistration) => boolean) => registrations.filter(predicate).length;

  return <>
    <Heading eyebrow="PARTICIPANTS" title="Registration directory" copy="Real student registrations for the selected event, straight from Nexora." />
    <div className="console-metrics">
      {[
        { label: "Confirmed", value: count(row => row.status === "confirmed") },
        { label: "Waitlisted", value: count(row => row.status === "waitlisted") },
        { label: "Checked in", value: count(row => row.status === "checked_in") },
        { label: "Payment pending", value: count(row => ["awaiting_reference", "pending_verification"].includes(row.paymentStatus)) }
      ].map(item => <button key={item.label}><span>{item.label}</span><strong>{item.value}</strong><small>{event?.title || "No event selected"}</small></button>)}
    </div>
    <div className="participant-toolbar console-card">
      <select value={eventId} onChange={e => setChosenEventId(e.target.value)}>{events.length === 0 ? <option value="">No events yet</option> : events.map(item => <option key={item.id} value={item.id}>{item.title}</option>)}</select>
      <input value={query} onChange={e => setQuery(e.target.value)} placeholder="Search name, email, team or transaction" />
      <select value={status} onChange={e => setStatus(e.target.value)}><option>All</option>{Object.entries(REGISTRATION_STATUS_LABELS).map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select>
      <select value={payment} onChange={e => setPayment(e.target.value)}><option>All</option>{Object.entries(PAYMENT_STATUS_LABELS).map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select>
      <button className="inline-action" disabled={busy || !registrations.some(row => row.status === "waitlisted")} onClick={() => void act("promoteWaitlist", {})}>Promote waitlist</button>
      <button className="inline-action" onClick={reload} aria-label="Reload registrations"><RefreshCw size={14} /></button>
    </div>
    <div className="participant-table console-card">
      <div className="participant-head"><span>Participant</span><span>Registration</span><span>Payment</span><span>Team</span><span>Actions</span></div>
      {loading && <p className="empty-copy">Loading registrations…</p>}
      {!loading && rows.length === 0 && <p className="empty-copy">{registrations.length === 0 ? "No student has registered for this event yet." : "No registrations match these filters."}</p>}
      {rows.map(row => <div className="participant-row" key={row.id}>
        <span><strong>{row.name}</strong><small>{row.email}<br />{row.college}</small></span>
        <span>{REGISTRATION_STATUS_LABELS[row.status]}</span>
        <span>{PAYMENT_STATUS_LABELS[row.paymentStatus]}{row.paymentTransactionId ? <small><br />{row.paymentTransactionId}</small> : null}</span>
        <span>{row.teamId || "Individual"}<small>{row.role || ""}</small></span>
        <div>
          {row.paymentStatus === "pending_verification" && <>
            <button disabled={busy} onClick={() => void act("setPaymentStatus", { registrationId: row.id, paymentStatus: "verified" })}>Verify payment</button>
            <button disabled={busy} onClick={() => void act("setPaymentStatus", { registrationId: row.id, paymentStatus: "rejected", reason: "Payment could not be verified" })}>Reject payment</button>
          </>}
          {["confirmed", "checked_in", "no_show"].includes(row.status) && <>
            <button disabled={busy || row.status === "checked_in"} onClick={() => void act("setRegistrationStatus", { registrationId: row.id, status: "checked_in" })}>Check in</button>
            <button disabled={busy || row.status === "no_show"} onClick={() => void act("setRegistrationStatus", { registrationId: row.id, status: "no_show" })}>No-show</button>
          </>}
          {row.paymentTransactionId && <button onClick={() => void navigator.clipboard.writeText(row.paymentTransactionId)}>Copy payment ID</button>}
        </div>
      </div>)}
    </div>
  </>;
}

/* ---------------------------------------------------------------- activity */

function ActivityPanel() {
  const { events } = useOrganizerData();
  const [chosenEventId, setChosenEventId] = useState("");
  const [state, setState] = useState<{ key: string; logs: CampusEventAuditLog[] }>({ key: "", logs: [] });

  const eventId = events.some(item => item.id === chosenEventId) ? chosenEventId : events[0]?.id || "";
  const loading = state.key !== eventId;
  const logs = state.key === eventId ? state.logs : [];

  useEffect(() => {
    let cancelled = false;
    void (eventId ? getEventAuditLogs(eventId) : Promise.resolve([] as CampusEventAuditLog[]))
      .then(rows => { if (!cancelled) setState({ key: eventId, logs: rows }); })
      .catch(() => { if (!cancelled) setState({ key: eventId, logs: [] }); });
    return () => { cancelled = true; };
  }, [eventId]);

  return <>
    <Heading eyebrow="AUDIT HISTORY" title="Event activity" copy="Server-recorded actions for this event: edits, status changes, payments, check-ins and exports." />
    <div className="participant-toolbar console-card"><select value={eventId} onChange={e => setChosenEventId(e.target.value)}>{events.length === 0 ? <option value="">No events yet</option> : events.map(event => <option value={event.id} key={event.id}>{event.title}</option>)}</select></div>
    <div className="module-list">
      {loading && <p className="empty-copy">Loading activity…</p>}
      {!loading && logs.length === 0 && <p className="empty-copy">No recorded activity for this event yet.</p>}
      {logs.map(log => <article className="console-card module-row" key={log.id}>
        <div><small>{log.createdAt ? new Date(toMillis(log.createdAt)).toLocaleString("en-IN") : "—"}</small><h2>{log.action.replace(/_/g, " ")}</h2><p>actor {log.actorId.slice(0, 8)}</p></div>
        <b>Audited</b>
      </article>)}
    </div>
  </>;
}

/* ---------------------------------------------------------------- organisation */

function OrganizationPanel() {
  const { selectedOrganization, selectedOrganizationId, run, busy, error } = useOrganizerData();
  if (!selectedOrganization) return <p className="empty-copy">Select an organisation first.</p>;
  const save = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    void run("updateOrganization", {
      organizationId: selectedOrganizationId,
      name: formValue(data, "name"),
      type: formValue(data, "type"),
      description: formValue(data, "description"),
      website: formValue(data, "website"),
      contactEmail: formValue(data, "contactEmail")
    });
  };
  return <>
    <Heading eyebrow="ORGANISATION" title="Organisation profile" copy="The verified identity your campus events are published under." />
    <section className="console-card settings-card">
      <div className="verification-row"><span>{selectedOrganization.status === "verified" ? "Verified" : selectedOrganization.status === "rejected" ? "Changes requested" : "Pending verification"}</span>{selectedOrganization.reviewNote && <p>{selectedOrganization.reviewNote}</p>}</div>
      <form onSubmit={save}>
        <label><span>Name *</span><input name="name" defaultValue={selectedOrganization.name} required /></label>
        <label><span>Organisation type</span><select name="type" defaultValue={selectedOrganization.type}>{[["college_club", "College club"], ["student_chapter", "Student chapter"], ["technical_fest", "Technical fest"], ["college_department", "College department"], ["other", "Other"]].map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></label>
        <label><span>Official website</span><input name="website" type="url" defaultValue={selectedOrganization.website} /></label>
        <label><span>Contact email *</span><input name="contactEmail" type="email" defaultValue={selectedOrganization.contactEmail} required /></label>
        <label className="full"><span>Description</span><textarea name="description" defaultValue={selectedOrganization.description} /></label>
        {error && <p className="form-error">{error}</p>}
        <button className="console-primary" disabled={busy}>{busy ? "Saving…" : "Save organisation"}</button>
      </form>
    </section>
  </>;
}

function TeamPanel() {
  const { members, invitations, selectedOrganizationId, run, busy } = useOrganizerData();
  const [inviting, setInviting] = useState(false);
  const invite = (data: FormData) => run("inviteOrganizationMember", {
    organizationId: selectedOrganizationId,
    email: formValue(data, "email"),
    role: formValue(data, "role")
  });
  const roleOptions = [
    { value: "admin", label: "Admin" },
    { value: "event_manager", label: "Event manager" },
    { value: "check_in_staff", label: "Check-in staff" },
    { value: "viewer", label: "Viewer" }
  ];
  return <>
    <Heading eyebrow="WORKSPACE ADMINISTRATION" title="Team & access" copy="Invite people who already have a Nexora account and assign their organisation role." action="Invite member" onAction={() => setInviting(true)} />
    {inviting && <QuickForm title="Invite organisation member" submitLabel="Send invitation" onSubmit={invite} onClose={() => setInviting(false)} fields={[
      { name: "email", label: "Existing Nexora account email", type: "email", required: true },
      { name: "role", label: "Role", options: roleOptions, required: true }
    ]} />}
    <div className="module-list">
      {invitations.map(invitation => <article className="console-card module-row" key={invitation.id}>
        <div><small>Invitation · {invitation.status}</small><h2>{invitation.email}</h2><p>{ORGANIZATION_ROLE_LABELS[invitation.role]}</p></div>
        {invitation.status === "pending" && <button className="inline-action" disabled={busy} onClick={() => void run("revokeOrganizationInvitation", { organizationId: selectedOrganizationId, invitationId: invitation.id })}>Revoke</button>}
      </article>)}
      {members.map(member => <article className="console-card module-row" key={member.uid}>
        <div><small>{ORGANIZATION_ROLE_LABELS[member.role]}</small><h2>{member.displayName || member.email}</h2><p>{member.email}</p></div>
        {member.role !== "owner" && <div className="event-actions">
          <select defaultValue={member.role} disabled={busy} onChange={e => void run("updateOrganizationMemberRole", { organizationId: selectedOrganizationId, memberId: member.uid, role: e.target.value })}>{roleOptions.map(option => <option key={option.value} value={option.value}>{option.label}</option>)}</select>
          <button disabled={busy} onClick={() => void run("removeOrganizationMember", { organizationId: selectedOrganizationId, memberId: member.uid })}>Remove</button>
        </div>}
      </article>)}
    </div>
  </>;
}

function SettingsPanel() {
  const { selectedOrganization, selectedOrganizationId, events } = useOrganizerData();
  return <>
    <Heading eyebrow="WORKSPACE SETTINGS" title="Settings" copy="How this workspace connects to the rest of Nexora." />
    <section className="console-card settings-card">
      <div className="setting-row"><div><strong>Organisation</strong><span>{selectedOrganization?.name || "None selected"}</span></div><b>{selectedOrganizationId.slice(0, 8) || "—"}</b></div>
      <div className="setting-row"><div><strong>Event storage</strong><span>campus_events · shared with the Nexora app and admin review</span></div><b>Connected</b></div>
      <div className="setting-row"><div><strong>Student registration</strong><span>Students register on tonexora.com and in the Nexora app.</span></div><b>Live</b></div>
      <div className="setting-row"><div><strong>Events in this organisation</strong><span>{events.length} total · {events.filter(event => event.status === "published").length} published</span></div><b>Synced</b></div>
    </section>
  </>;
}

/* ---------------------------------------------------------------- shell */

function Sidebar({ active, setActive, mobileOpen, close }: { active: Panel; setActive: (panel: Panel) => void; mobileOpen: boolean; close: () => void }) {
  const { user, signOutUser } = useAuth();
  const { organizations, selectedOrganization, selectedOrganizationId, setSelectedOrganizationId, events } = useOrganizerData();
  const [switcherOpen, setSwitcherOpen] = useState(false);
  const choose = (panel: Panel) => { setActive(panel); close(); };
  const pending = events.filter(event => event.status === "pending_review").length;

  return <aside className={`console-sidebar ${mobileOpen ? "mobile-open" : ""}`}>
    <div className="console-brand"><Brand /><button onClick={close} aria-label="Close navigation"><X size={19} /></button></div>
    <div className="workspace-switcher-wrap">
      <button className="workspace-switcher" onClick={() => setSwitcherOpen(open => !open)} aria-expanded={switcherOpen}>
        <span>{initials(selectedOrganization?.name || "NA")}</span>
        <div><strong>{selectedOrganization?.name || "No organisation"}</strong><small>{organizations.length > 1 ? `${organizations.length} organisations` : "Organiser workspace"}</small></div>
        <ChevronDown size={14} />
      </button>
      {switcherOpen && organizations.length > 0 && <div className="workspace-menu">{organizations.map(organization => <button key={organization.id} className={organization.id === selectedOrganizationId ? "active" : ""} onClick={() => { setSelectedOrganizationId(organization.id!); setSwitcherOpen(false); }}>{organization.name}</button>)}</div>}
    </div>
    <nav className="console-nav">{(["OPERATE", "WORKSPACE"] as const).map(group => <div className="nav-group" key={group}><p>{group}</p>{nav.filter(item => item.group === group).map(({ label, icon: Icon }) => <button className={active === label ? "active" : ""} key={label} onClick={() => choose(label)}><Icon size={17} /><span>{label}</span>{label === "Events" && pending > 0 && <b>{pending}</b>}</button>)}</div>)}</nav>
    <div className="console-help"><CheckCircle2 size={17} /><div><strong>Connected to Nexora</strong><p>Published events reach students on the website and app.</p></div></div>
    <div className="console-account"><span>{initials(user?.displayName || user?.email || "Owner")}</span><div><strong>{user?.displayName || "Workspace owner"}</strong><small>{user?.email}</small></div><button onClick={() => void signOutUser()} title="Sign out" aria-label="Sign out"><LogOut size={15} /></button></div>
  </aside>;
}

export function DashboardShell() {
  const { organizations, loading, busy, error, clearError, refresh } = useOrganizerData();
  const [active, setActive] = useState<Panel>("Overview");
  const [mobileOpen, setMobileOpen] = useState(false);

  if (loading && organizations.length === 0) {
    return <div className="auth-loading"><span className="auth-spinner" /><strong>Loading your organiser workspace…</strong></div>;
  }

  if (organizations.length === 0) {
    return <div className="console-shell console-shell-plain"><main className="console-main"><CreateOrganization /></main></div>;
  }

  return <div className="console-shell">
    <Sidebar active={active} setActive={setActive} mobileOpen={mobileOpen} close={() => setMobileOpen(false)} />
    {mobileOpen && <button className="sidebar-scrim" onClick={() => setMobileOpen(false)} aria-label="Close navigation" />}
    <main className="console-main">
      <header className="console-topbar">
        <button className="console-mobile-menu" onClick={() => setMobileOpen(true)} aria-label="Open navigation"><Menu size={20} /></button>
        <div className="console-search"><Search size={15} /><span>{active}</span></div>
        <div className="console-actions">
          <span className={`workspace-save ${error ? "error" : busy ? "saving" : ""}`}>{error || (busy ? "Saving…" : "Connected")}</span>
          {error && <button onClick={clearError} aria-label="Dismiss error"><X size={16} /></button>}
          <button onClick={() => void refresh()} aria-label="Refresh workspace" title="Refresh"><RefreshCw size={17} /></button>
          <button aria-label="Notifications" title="Notifications"><Bell size={18} /></button>
        </div>
      </header>
      <div className="console-content">
        {active === "Overview" ? <Overview navigate={setActive} />
          : active === "Events" ? <EventsPanel navigate={setActive} />
          : active === "Participants" ? <ParticipantsPanel />
          : active === "Activity" ? <ActivityPanel />
          : active === "Organization" ? <OrganizationPanel />
          : active === "Team & access" ? <TeamPanel />
          : <SettingsPanel />}
      </div>
    </main>
  </div>;
}
