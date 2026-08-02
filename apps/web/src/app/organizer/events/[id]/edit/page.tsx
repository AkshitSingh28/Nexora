"use client";

import { useEffect, useMemo, useState } from "react";
import { useParams } from "next/navigation";
import { OrganizerEventForm } from "@/components/organizer/OrganizerEventForm";
import { useOrganizerData } from "@/lib/organizer/OrganizerData";
import { getEventFields } from "@/lib/campus-events";
import type { CampusEventField } from "@/lib/schemas";

export default function EditOrganizerEventPage() {
  const params = useParams<{ id: string }>();
  const { events, loading } = useOrganizerData();
  const event = useMemo(() => events.find((item) => item.id === params.id), [events, params.id]);
  const [fields, setFields] = useState<CampusEventField[] | null>(null);
  useEffect(() => { if (event?.id) getEventFields(event.id).then(setFields).catch(() => setFields([])); }, [event?.id]);
  if (loading || fields === null) return <div className="org-empty">Loading event draft…</div>;
  if (!event) return <div className="org-empty">Event not found.</div>;
  return <OrganizerEventForm event={event} fields={fields} />;
}
