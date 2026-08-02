"use client";

import { useEffect, useId, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth-context";
import { campusEventCommand } from "@/lib/campus-events";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import type { CampusEvent, CampusEventField } from "@/lib/schemas";

type EditableField = CampusEventField & { optionText?: string };

function localDateTime(value?: string) {
  if (!value) return "";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value.slice(0, 16);
  const local = new Date(date.getTime() - date.getTimezoneOffset() * 60000);
  return local.toISOString().slice(0, 16);
}

function iso(value: string) {
  return value ? new Date(value).toISOString() : "";
}

async function pngDataUrl(file: File): Promise<string> {
  if (file.type !== "image/png" || file.size < 1 || file.size > 250 * 1024) {
    throw new Error("Upload a PNG QR image smaller than 250 KB.");
  }
  return await new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result || ""));
    reader.onerror = () => reject(new Error("Could not read the QR image."));
    reader.readAsDataURL(file);
  });
}

function friendlyLocalDateTime(value: string) {
  if (!value) return "Choose date and time";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "Choose date and time";
  return date.toLocaleString("en-IN", {
    day: "numeric", month: "short", year: "numeric", hour: "numeric", minute: "2-digit",
  });
}

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

function padDatePart(value: number) {
  return String(value).padStart(2, "0");
}

function dateParts(value: string) {
  const today = new Date();
  const [date = "", time = ""] = value.split("T");
  const [year, month, day] = date.split("-").map(Number);
  const [hourText = "", minuteText = ""] = time.split(":");
  const hour = hourText === "" ? Number.NaN : Number(hourText);
  const minute = minuteText === "" ? Number.NaN : Number(minuteText);
  return {
    year: year || today.getFullYear(),
    month: month || today.getMonth() + 1,
    day: day || today.getDate(),
    hour: Number.isFinite(hour) ? hour : 9,
    minute: Number.isFinite(minute) ? minute : 0,
  };
}

function daysInMonth(year: number, month: number) {
  return new Date(year, month, 0).getDate();
}

function DateTimeDialogField({ name, label, defaultValue, required = false }: {
  name: string; label: string; defaultValue: string; required?: boolean;
}) {
  const fieldId = useId();
  const [value, setValue] = useState(defaultValue);
  const [draftDate, setDraftDate] = useState(defaultValue.slice(0, 10));
  const [draftTime, setDraftTime] = useState(defaultValue.slice(11, 16) || "09:00");
  const [open, setOpen] = useState(false);

  useEffect(() => {
    if (!open) return;
    const closeOnEscape = (event: KeyboardEvent) => { if (event.key === "Escape") setOpen(false); };
    window.addEventListener("keydown", closeOnEscape);
    return () => window.removeEventListener("keydown", closeOnEscape);
  }, [open]);

  const show = () => {
    const parts = dateParts(value);
    setDraftDate(`${parts.year}-${padDatePart(parts.month)}-${padDatePart(parts.day)}`);
    setDraftTime(`${padDatePart(parts.hour)}:${padDatePart(parts.minute)}`);
    setOpen(true);
  };

  const selected = dateParts(`${draftDate}T${draftTime}`);
  const currentYear = new Date().getFullYear();
  const yearOptions = Array.from({ length: 12 }, (_, index) => currentYear - 1 + index);
  if (!yearOptions.includes(selected.year)) yearOptions.push(selected.year);
  yearOptions.sort((a, b) => a - b);
  const dayOptions = Array.from({ length: daysInMonth(selected.year, selected.month) }, (_, index) => index + 1);
  const hour12 = selected.hour % 12 || 12;
  const period = selected.hour >= 12 ? "PM" : "AM";

  const updateDate = (patch: Partial<Pick<typeof selected, "year" | "month" | "day">>) => {
    const year = patch.year ?? selected.year;
    const month = patch.month ?? selected.month;
    const day = Math.min(patch.day ?? selected.day, daysInMonth(year, month));
    setDraftDate(`${year}-${padDatePart(month)}-${padDatePart(day)}`);
  };

  const updateTime = (nextHour12: number, nextMinute: number, nextPeriod: string) => {
    const hour = (nextHour12 % 12) + (nextPeriod === "PM" ? 12 : 0);
    setDraftTime(`${padDatePart(hour)}:${padDatePart(nextMinute)}`);
  };

  return <div className="org-field">
    <label>{label}{required ? " *" : ""}</label>
    <input type="hidden" name={name} value={value} />
    <button type="button" className={`org-date-trigger${value ? " has-value" : ""}`} onClick={show} aria-haspopup="dialog" aria-label={label}>
      <span>{friendlyLocalDateTime(value)}</span><span aria-hidden="true">▣</span>
    </button>
    {open && <div className="org-dialog-backdrop" onMouseDown={() => setOpen(false)}>
      <div className="org-date-dialog" role="dialog" aria-modal="true" aria-label={`Select ${label.toLowerCase()}`} onMouseDown={(event) => event.stopPropagation()}>
        <div className="org-date-dialog-head"><div><div className="org-eyebrow">Date and time</div><h3>{label}</h3></div><button type="button" className="org-dialog-close" aria-label="Close" onClick={() => setOpen(false)}>×</button></div>
        <div className="org-date-dialog-fields">
          <fieldset className="org-date-picker-group">
            <legend>Date</legend>
            <div className="org-date-select-row org-date-select-row-date">
              <div><label htmlFor={`${fieldId}-day`}>Day</label><select id={`${fieldId}-day`} value={selected.day} onChange={(event) => updateDate({ day: Number(event.target.value) })} autoFocus>{dayOptions.map((day) => <option key={day} value={day}>{day}</option>)}</select></div>
              <div><label htmlFor={`${fieldId}-month`}>Month</label><select id={`${fieldId}-month`} value={selected.month} onChange={(event) => updateDate({ month: Number(event.target.value) })}>{MONTHS.map((month, index) => <option key={month} value={index + 1}>{month}</option>)}</select></div>
              <div><label htmlFor={`${fieldId}-year`}>Year</label><select id={`${fieldId}-year`} value={selected.year} onChange={(event) => updateDate({ year: Number(event.target.value) })}>{yearOptions.map((year) => <option key={year} value={year}>{year}</option>)}</select></div>
            </div>
          </fieldset>
          <fieldset className="org-date-picker-group">
            <legend>Time</legend>
            <div className="org-date-select-row org-date-select-row-time">
              <div><label htmlFor={`${fieldId}-hour`}>Hour</label><select id={`${fieldId}-hour`} value={hour12} onChange={(event) => updateTime(Number(event.target.value), selected.minute, period)}>{Array.from({ length: 12 }, (_, index) => index + 1).map((hour) => <option key={hour} value={hour}>{hour}</option>)}</select></div>
              <div><label htmlFor={`${fieldId}-minute`}>Minute</label><select id={`${fieldId}-minute`} value={selected.minute} onChange={(event) => updateTime(hour12, Number(event.target.value), period)}>{Array.from({ length: 60 }, (_, minute) => minute).map((minute) => <option key={minute} value={minute}>{padDatePart(minute)}</option>)}</select></div>
              <div><label htmlFor={`${fieldId}-period`}>Period</label><select id={`${fieldId}-period`} value={period} onChange={(event) => updateTime(hour12, selected.minute, event.target.value)}><option>AM</option><option>PM</option></select></div>
            </div>
          </fieldset>
        </div>
        <div className="org-date-summary">{friendlyLocalDateTime(`${draftDate}T${draftTime}`)}</div>
        <div className="org-date-dialog-actions">
          {!required && <button type="button" className="org-btn org-btn-ghost" onClick={() => { setValue(""); setOpen(false); }}>Clear</button>}
          <span />
          <button type="button" className="org-btn org-btn-ghost" onClick={() => setOpen(false)}>Cancel</button>
          <button type="button" className="org-btn org-btn-primary" onClick={() => { setValue(`${draftDate}T${draftTime}`); setOpen(false); }}>Apply</button>
        </div>
      </div>
    </div>}
  </div>;
}

export function OrganizerEventForm({ event, fields = [] }: { event?: CampusEvent; fields?: CampusEventField[] }) {
  const { user } = useAuth();
  const { organizations, selectedOrganizationId, refresh } = useOrganizerData();
  const router = useRouter();
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const [customFields, setCustomFields] = useState<EditableField[]>(fields.map((field) => ({ ...field, optionText: field.options.join(", ") })));
  const [paymentType, setPaymentType] = useState<"free" | "upi_manual">(event?.paymentType || "free");
  const [paymentQrMode, setPaymentQrMode] = useState<"generated_upi" | "uploaded_qr">(event?.paymentQrMode || "generated_upi");
  const organizationId = event?.organizationId || selectedOrganizationId || organizations[0]?.id || "";
  const title = event ? "Edit event" : "Create an event";
  const subtitle = event ? "Changes to a submitted event return it to draft for review." : "Build a registration page that feels native to Nexora.";

  const locked = event ? !["draft", "pending_review"].includes(event.status) : false;
  const submitLabel = event ? "Save draft" : "Create draft";
  const defaultValues = useMemo(() => ({
    title: event?.title || "", summary: event?.summary || "", description: event?.description || "",
    category: event?.category || "Competition", mode: event?.mode || "in_person", venue: event?.venue || "",
    eligibility: event?.eligibility || "", rules: event?.rules || "", contactEmail: event?.contactEmail || user?.email || "",
    website: event?.website || "", registrationMode: event?.registrationMode || "individual",
    registrationOpenAt: localDateTime(event?.registrationOpenAt), registrationCloseAt: localDateTime(event?.registrationCloseAt),
    eventStartAt: localDateTime(event?.eventStartAt), eventEndAt: localDateTime(event?.eventEndAt),
    capacity: event?.capacity || 100, teamMin: event?.teamMin || 2, teamMax: event?.teamMax || 4,
    feeAmount: event?.feeAmountPaise ? (event.feeAmountPaise / 100).toFixed(2) : "",
    paymentPayeeName: event?.paymentPayeeName || "", paymentUpiId: event?.paymentUpiId || "",
    paymentInstructions: event?.paymentInstructions || "",
  }), [event, user?.email]);

  const addField = () => setCustomFields((current) => [...current, {
    id: `field_${Date.now()}`, label: "", type: "text", required: false, options: [], order: current.length, optionText: "",
  }]);

  const updateField = (index: number, patch: Partial<EditableField>) => setCustomFields((current) => current.map((field, i) => i === index ? { ...field, ...patch } : field));

  const save = async (form: HTMLFormElement) => {
    if (!user) return;
    const data = new FormData(form);
    const registrationOpenAt = String(data.get("registrationOpenAt") || "");
    const registrationCloseAt = String(data.get("registrationCloseAt") || "");
    const eventStartAt = String(data.get("eventStartAt") || "");
    const eventEndAt = String(data.get("eventEndAt") || "");
    if (!registrationCloseAt || !eventStartAt) {
      setError("Choose the registration closing time and event start time.");
      return;
    }
    if (registrationOpenAt && new Date(registrationOpenAt) > new Date(registrationCloseAt)) {
      setError("Registration must open before it closes.");
      return;
    }
    if (new Date(registrationCloseAt) > new Date(eventStartAt)) {
      setError("Registration must close before the event starts.");
      return;
    }
    if (eventEndAt && new Date(eventStartAt) > new Date(eventEndAt)) {
      setError("The event must end after it starts.");
      return;
    }
    let paymentQrImage = "";
    const qrFile = data.get("paymentQrImage");
    if (qrFile instanceof File && qrFile.size > 0) {
      try { paymentQrImage = await pngDataUrl(qrFile); }
      catch (err) { setError(err instanceof Error ? err.message : "Could not read the QR image."); return; }
    }
    setSaving(true); setError("");
    const payload = {
      organizationId: String(data.get("organizationId") || organizationId),
      title: String(data.get("title") || ""), summary: String(data.get("summary") || ""),
      description: String(data.get("description") || ""), category: String(data.get("category") || "Competition"),
      mode: String(data.get("mode") || "in_person"), venue: String(data.get("venue") || ""),
      eligibility: String(data.get("eligibility") || ""), rules: String(data.get("rules") || ""),
      contactEmail: String(data.get("contactEmail") || ""), website: String(data.get("website") || ""),
      registrationMode: String(data.get("registrationMode") || "individual"),
      registrationOpenAt: iso(registrationOpenAt),
      registrationCloseAt: iso(registrationCloseAt),
      eventStartAt: iso(eventStartAt), eventEndAt: iso(eventEndAt),
      capacity: Number(data.get("capacity") || 100), teamMin: Number(data.get("teamMin") || 2), teamMax: Number(data.get("teamMax") || 4),
      paymentType,
      feeAmountPaise: paymentType === "upi_manual" ? Math.round(Number(data.get("feeAmount") || 0) * 100) : 0,
      paymentPayeeName: String(data.get("paymentPayeeName") || ""),
      paymentQrMode,
      paymentUpiId: String(data.get("paymentUpiId") || ""),
      paymentInstructions: String(data.get("paymentInstructions") || ""),
      paymentAuthorizationAccepted: data.get("paymentAuthorizationAccepted") === "yes",
      paymentQrImage,
      formFields: customFields.map((field, order) => ({
        id: field.id, label: field.label, type: field.type, required: field.required, order,
        options: (field.optionText || "").split(",").map((option) => option.trim()).filter(Boolean),
      })),
    };
    try {
      if (event?.id) {
        await campusEventCommand(user, "updateEvent", { ...payload, eventId: event.id });
        await refresh();
        router.push(`/organizer/events/${event.id}`);
      } else {
        const result = await campusEventCommand<{ event: { id: string } }>(user, "createEvent", payload);
        await refresh();
        router.push(`/organizer/events/${result.event.id}`);
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not save this event.");
    } finally { setSaving(false); }
  };

  if (!organizationId) return <div className="org-empty"><h3>Create your organization first</h3><p>An organization owns each campus event and its participant data.</p><button className="org-btn org-btn-primary" onClick={() => router.push("/organizer/organization")}>Create organization</button></div>;

  return (
    <>
      <div className="org-page-head"><div><div className="org-eyebrow">Event builder</div><h1>{title}</h1><p>{subtitle}</p></div></div>
      {error && <div className="org-alert org-alert-error">{error}</div>}
      {locked && <div className="org-alert">Published events are locked in Phase 1. Close or complete the event from its overview.</div>}
      <form className="org-form" onSubmit={(e) => { e.preventDefault(); void save(e.currentTarget); }}>
        <section className="org-form-section"><h2>Event identity</h2><p>These details appear on Discover and the public registration page.</p><div className="org-fields">
          <div className="org-field"><label>Organization</label><select name="organizationId" defaultValue={organizationId} disabled={Boolean(event)}>{organizations.map((org) => <option key={org.id} value={org.id}>{org.name}</option>)}</select></div>
          <div className="org-field"><label>Event title *</label><input name="title" defaultValue={defaultValues.title} required maxLength={140} /></div>
          <div className="org-field"><label>Category</label><select name="category" defaultValue={defaultValues.category}><option>Competition</option><option>Hackathon</option><option>Workshop</option><option>Ideathon</option><option>Conference</option><option>Other</option></select></div>
          <div className="org-field"><label>Format</label><select name="mode" defaultValue={defaultValues.mode}><option value="in_person">In person</option><option value="online">Online</option><option value="hybrid">Hybrid</option></select></div>
          <div className="org-field org-field-full"><label>Short summary *</label><input name="summary" defaultValue={defaultValues.summary} required maxLength={240} placeholder="One clear sentence students can act on" /></div>
          <div className="org-field org-field-full"><label>Description *</label><textarea name="description" defaultValue={defaultValues.description} required maxLength={5000} /></div>
          <div className="org-field"><label>Venue or online location</label><input name="venue" defaultValue={defaultValues.venue} maxLength={240} /></div>
          <div className="org-field"><label>Organizer website</label><input name="website" defaultValue={defaultValues.website} type="url" placeholder="https://" /></div>
          <div className="org-field"><label>Contact email *</label><input name="contactEmail" defaultValue={defaultValues.contactEmail} type="email" required /></div>
          <div className="org-field"><label>Eligibility</label><input name="eligibility" defaultValue={defaultValues.eligibility} maxLength={500} /></div>
          <div className="org-field org-field-full"><label>Official rules *</label><textarea name="rules" defaultValue={defaultValues.rules} required maxLength={5000} /><small>State that the organizer—not Apple or Google—runs and sponsors the event.</small></div>
        </div></section>

        <section className="org-form-section"><h2>Dates and registration</h2><p>Nexora enforces registration opening, closing, and capacity on the server.</p><div className="org-fields">
          <div className="org-field"><label>Registration format</label><select name="registrationMode" defaultValue={defaultValues.registrationMode}><option value="individual">Individual</option><option value="team">Team</option></select></div>
          <div className="org-field"><label>Capacity</label><input name="capacity" type="number" min="1" max="10000" defaultValue={defaultValues.capacity} /><small>Individuals for individual events; teams for team events.</small></div>
          <DateTimeDialogField name="registrationOpenAt" label="Registration opens" defaultValue={defaultValues.registrationOpenAt} />
          <DateTimeDialogField name="registrationCloseAt" label="Registration closes" defaultValue={defaultValues.registrationCloseAt} required />
          <DateTimeDialogField name="eventStartAt" label="Event starts" defaultValue={defaultValues.eventStartAt} required />
          <DateTimeDialogField name="eventEndAt" label="Event ends" defaultValue={defaultValues.eventEndAt} />
          <div className="org-field"><label>Minimum team size</label><input name="teamMin" type="number" min="1" max="20" defaultValue={defaultValues.teamMin} /></div>
          <div className="org-field"><label>Maximum team size</label><input name="teamMax" type="number" min="1" max="20" defaultValue={defaultValues.teamMax} /></div>
        </div></section>

        <section className="org-form-section"><h2>Entry fee</h2><p>Payments go directly to the school or organization. Nexora only records the transaction reference for manual verification.</p><div className="org-fields">
          <div className="org-field"><label>Event payment</label><select value={paymentType} onChange={(event) => setPaymentType(event.target.value as "free" | "upi_manual")}><option value="free">Free event</option><option value="upi_manual">Paid via school UPI</option></select></div>
          {paymentType === "upi_manual" && <>
            <div className="org-field"><label>Fee per participant (₹) *</label><input name="feeAmount" type="number" min="1" max="1000000" step="0.01" required defaultValue={defaultValues.feeAmount} /></div>
            <div className="org-field"><label>Payment receiver *</label><input name="paymentPayeeName" required maxLength={120} defaultValue={defaultValues.paymentPayeeName} placeholder="School or organization name" /></div>
            <div className="org-field"><label>QR method</label><select value={paymentQrMode} onChange={(event) => setPaymentQrMode(event.target.value as "generated_upi" | "uploaded_qr")}><option value="generated_upi">Generate from UPI ID</option><option value="uploaded_qr">Upload existing QR</option></select></div>
            <div className="org-field"><label>School UPI ID {paymentQrMode === "generated_upi" ? "*" : "(optional)"}</label><input name="paymentUpiId" required={paymentQrMode === "generated_upi"} maxLength={160} defaultValue={defaultValues.paymentUpiId} placeholder="school@bank" /></div>
            {paymentQrMode === "uploaded_qr" && <div className="org-field org-field-full"><label>UPI QR image {event?.paymentQrUrl ? "(replace existing)" : "*"}</label><input name="paymentQrImage" type="file" accept="image/png" required={!event?.paymentQrUrl} /><small>PNG only, maximum 250 KB. The QR is shown publicly on the registration page.</small>{event?.paymentQrUrl && <a href={event.paymentQrUrl} target="_blank" rel="noreferrer" className="org-btn org-btn-ghost" style={{ width: "fit-content" }}>View current QR</a>}</div>}
            <div className="org-field org-field-full"><label>Payment instructions</label><textarea name="paymentInstructions" maxLength={500} defaultValue={defaultValues.paymentInstructions} placeholder="Example: Include the participant name in the payment note." /></div>
            <div className="org-field org-field-full"><label className="org-payment-consent"><input name="paymentAuthorizationAccepted" type="checkbox" value="yes" required defaultChecked={event?.paymentAuthorizationAccepted} /> I confirm this UPI account belongs to the school or organization and I am authorized to collect this event fee.</label></div>
          </>}
        </div></section>

        <section className="org-form-section"><h2>Registration questions</h2><p>Standard name, email, college, and phone fields are included automatically. Add up to 15 event-specific questions.</p>
          {customFields.map((field, index) => <div className="org-custom-field" key={field.id}>
            <div className="org-field"><label>Question</label><input value={field.label} onChange={(e) => updateField(index, { label: e.target.value })} maxLength={140} /></div>
            <div className="org-field"><label>Type</label><select value={field.type} onChange={(e) => updateField(index, { type: e.target.value as EditableField["type"] })}><option value="text">Short text</option><option value="long_text">Long text</option><option value="single_choice">Single choice</option><option value="multiple_choice">Multiple choice</option><option value="consent">Consent checkbox</option></select></div>
            <div className="org-field"><label>Choices</label><input value={field.optionText || ""} disabled={!field.type.includes("choice")} placeholder="Option A, Option B" onChange={(e) => updateField(index, { optionText: e.target.value })} /></div>
            <div style={{ display: "flex", gap: 8, alignItems: "center", paddingBottom: 10 }}><label style={{ fontSize: 11 }}><input type="checkbox" checked={field.required} onChange={(e) => updateField(index, { required: e.target.checked })} /> Required</label><button type="button" className="org-btn org-btn-ghost" onClick={() => setCustomFields((current) => current.filter((_, i) => i !== index))}>Remove</button></div>
          </div>)}
          {customFields.length < 15 && <button type="button" className="org-btn org-btn-secondary" style={{ marginTop: 12 }} onClick={addField}>+ Add question</button>}
        </section>
        <div className="org-form-actions"><button type="button" className="org-btn org-btn-ghost" onClick={() => router.back()}>Cancel</button><button disabled={saving || locked} className="org-btn org-btn-primary">{saving ? "Saving…" : submitLabel}</button></div>
      </form>
    </>
  );
}
