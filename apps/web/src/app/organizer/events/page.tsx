"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import { eventDate } from "@/lib/campus-events";

export default function OrganizerEventsPage() {
  const { events, loading } = useOrganizerData();
  const [filter, setFilter] = useState("all");
  const shown = useMemo(() => events.filter((event) => filter === "all" || event.status === filter), [events, filter]);
  return <><div className="org-page-head"><div><div className="org-eyebrow">Events</div><h1>Your campus events</h1><p>Draft, review, publish, and monitor registrations from one workspace.</p></div><Link href="/organizer/events/new" className="org-btn org-btn-primary">+ Create event</Link></div>
    <div style={{ display: "flex", gap: 8, marginBottom: 16, flexWrap: "wrap" }}>{["all", "draft", "pending_review", "published", "registration_closed", "completed", "cancelled", "archived"].map((status) => <button key={status} className={`org-btn ${filter === status ? "org-btn-primary" : "org-btn-ghost"}`} onClick={() => setFilter(status)}>{status.replaceAll("_", " ")}</button>)}</div>
    {loading ? <div className="org-empty">Loading events…</div> : shown.length === 0 ? <div className="org-empty"><h3>No events in this view</h3><p>Create a registration page or choose another status.</p></div> : <div className="org-event-list">{shown.map((event) => <Link href={`/organizer/events/${event.id}`} className="org-event-row" key={event.id}><div><h3>{event.title}</h3><p>{eventDate(event.eventStartAt)} · {event.registrationMode === "team" ? "Team registration" : "Individual registration"}</p></div><span className={`org-status org-status-${event.status}`}>{event.status.replaceAll("_", " ")}</span><strong>{event.registrationMode === "team" ? `${event.teamCount}/${event.capacity} teams` : `${event.registrationCount}/${event.capacity} people`}</strong></Link>)}</div>}
  </>;
}
