"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { eventDate, eventModeLabel, getPublishedEvents } from "@/lib/campus-events";
import type { CampusEvent } from "@/lib/schemas";

export function CampusEventsListing() {
  const [events, setEvents] = useState<CampusEvent[]>([]);
  const [loading, setLoading] = useState(true);
  useEffect(() => { getPublishedEvents().then(setEvents).catch(() => setEvents([])).finally(() => setLoading(false)); }, []);
  return <main className="ce-shell"><div className="ce-container"><section className="ce-hero"><div className="ce-kicker">Registration on Nexora</div><h1>College events that become part of your journey.</h1><p>Register for trusted campus events, keep deadlines in Track, and carry every serious experience forward on Nexora.</p><div className="ce-actions"><a href="https://organisers.tonexora.com/signin" className="ce-btn ce-btn-primary">Organise an event</a><Link href="/discover" className="ce-btn">Open Discover</Link></div></section>
    {loading ? <div className="ce-empty">Loading campus events…</div> : events.length === 0 ? <div className="ce-empty"><h2>The first campus events are being reviewed.</h2><p>College clubs can create registration drafts in Nexora Organisers.</p><a href="https://organisers.tonexora.com/signin" className="ce-btn ce-btn-primary">Create the first event</a></div> : <div className="ce-grid">{events.map((event) => <Link className="ce-card" href={`/campus-events/${event.slug}`} key={event.id}><div className="ce-card-top"><span className="ce-badge">Registration on Nexora</span><span className="ce-badge">{event.registrationMode}</span></div><h2>{event.title}</h2><p>{event.summary}</p><div className="ce-card-meta"><span>{event.organizationName}</span><span>{eventModeLabel(event.mode)}</span><span>{eventDate(event.eventStartAt, false)}</span></div></Link>)}</div>}
  </div></main>;
}
