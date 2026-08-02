"use client";

import { useParams } from "next/navigation";
import { OrganizerEventDetail } from "@/components/organizer/OrganizerEventDetail";

export default function OrganizerEventPage() {
  const params = useParams<{ id: string }>();
  return <OrganizerEventDetail eventId={params.id} />;
}
