"use client";

import "@/styles/campus-events.css";
import { useParams } from "next/navigation";
import { CampusEventPublic } from "@/components/campus-events/CampusEventPublic";

export default function CampusEventPage() {
  const params = useParams<{ slug: string }>();
  return <CampusEventPublic slug={params.slug} />;
}
