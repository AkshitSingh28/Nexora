"use client";

import Link from "next/link";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import { eventDate } from "@/lib/campus-events";

export default function OrganizerOverviewPage() {
  const { organizations, events, loading, error } = useOrganizerData();
  const published = events.filter((event) => event.status === "published").length;
  const capacityUsed = events.reduce((sum, event) => sum + (event.registrationMode === "team" ? event.teamCount : event.registrationCount), 0);
  const upcoming = events.filter((event) => event.status === "published").sort((a, b) => a.eventStartAt.localeCompare(b.eventStartAt)).slice(0, 4);

  return (
    <>
      <div className="org-page-head"><div><div className="org-eyebrow">Organizer overview</div><h1>Run registrations without the spreadsheet.</h1><p>Create a trusted event page, share one link, and keep every registration connected to the student&apos;s Nexora journey.</p></div><Link href="/organizer/events/new" className="org-btn org-btn-primary">+ Create event</Link></div>
      {error && <div className="org-alert org-alert-error">{error}</div>}
      {!loading && organizations.length === 0 && <div className="org-alert">Create your college, club, or chapter profile before publishing an event. <Link href="/organizer/organization" style={{ color: "white" }}>Set up organization →</Link></div>}
      <div className="org-grid">
        <div className="org-card org-stat"><span>Total events</span><strong>{events.length}</strong><p>Drafts and live registrations</p></div>
        <div className="org-card org-stat"><span>Published</span><strong>{published}</strong><p>Discoverable on Nexora</p></div>
        <div className="org-card org-stat"><span>Capacity used</span><strong>{capacityUsed}</strong><p>People for individual events; teams for team events</p></div>
      </div>
      <section className="org-section"><div className="org-section-head"><h2>Upcoming registrations</h2><Link href="/organizer/events" className="org-btn org-btn-ghost">View all</Link></div>
        {loading ? <div className="org-empty">Loading events…</div> : upcoming.length === 0 ? <div className="org-empty"><h3>No published event yet</h3><p>Your approved event will appear here with live registration totals.</p></div> : <div className="org-event-list">{upcoming.map((event) => <Link href={`/organizer/events/${event.id}`} className="org-event-row" key={event.id}><div><h3>{event.title}</h3><p>{event.organizationName} · {eventDate(event.eventStartAt)}</p></div><span className={`org-status org-status-${event.status}`}>{event.status.replaceAll("_", " ")}</span><strong>{event.registrationMode === "team" ? `${event.teamCount}/${event.capacity} teams` : `${event.registrationCount}/${event.capacity} people`}</strong></Link>)}</div>}
      </section>
    </>
  );
}
