"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { getEventAuditLogs } from "@/lib/campus-events";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import type { CampusEventAuditLog } from "@/lib/schemas";

function timestamp(value: unknown) {
  if (value && typeof value === "object" && "toDate" in value) return (value as { toDate: () => Date }).toDate().toLocaleString("en-IN");
  return "Just now";
}

export default function OrganizerActivityPage() {
  const params = useSearchParams();
  const { events, loading: eventsLoading } = useOrganizerData();
  const [eventId, setEventId] = useState(params.get("event") || "");
  const [logs, setLogs] = useState<CampusEventAuditLog[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  useEffect(() => { if (!eventId || !events.some((event) => event.id === eventId)) setEventId(events[0]?.id || ""); }, [eventId, events]);
  useEffect(() => {
    if (!eventId) { setLogs([]); return; }
    setLoading(true); setError("");
    getEventAuditLogs(eventId).then(setLogs).catch((reason) => setError(reason instanceof Error ? reason.message : "Could not load activity.")).finally(() => setLoading(false));
  }, [eventId]);
  return <><div className="org-page-head"><div><div className="org-eyebrow">Audit history</div><h1>Event activity</h1><p>Review server-recorded event, registration, attendance, export, and waitlist actions.</p></div></div>
    {error && <div className="org-alert org-alert-error">{error}</div>}
    <div className="org-card" style={{ marginBottom: 16 }}><div className="org-field"><label>Event</label><select value={eventId} disabled={eventsLoading} onChange={(event) => setEventId(event.target.value)}>{events.map((event) => <option key={event.id} value={event.id}>{event.title}</option>)}</select></div></div>
    {!eventId ? <div className="org-empty"><h3>No event selected</h3><p>Create an event to begin its audit history.</p></div> : loading ? <div className="org-empty">Loading event activity…</div> : logs.length === 0 ? <div className="org-empty"><h3>No recorded activity</h3></div> : <div className="org-event-list">{logs.map((log) => <article className="org-event-row" key={log.id}><div><h3>{log.action.replaceAll("_", " ")}</h3><p>{timestamp(log.createdAt)} · actor {log.actorId}</p></div><span className="org-status">Audited</span><small style={{ color: "#8f9bad" }}>{Object.keys(log.details).length ? Object.entries(log.details).map(([key, value]) => `${key}: ${String(value)}`).join(" · ") : "—"}</small></article>)}</div>}
  </>;
}
