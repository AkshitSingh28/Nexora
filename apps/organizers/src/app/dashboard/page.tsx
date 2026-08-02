import type { Metadata } from "next";
import { DashboardGate } from "@/components/dashboard-gate";
import { DashboardShell } from "@/components/dashboard-shell";
import { OrganizerDataProvider } from "@/components/organizer-data-provider";

export const metadata: Metadata = { title: "Organiser workspace", robots: { index: false, follow: false } };

export default function DashboardPage() {
  return <DashboardGate><OrganizerDataProvider><DashboardShell /></OrganizerDataProvider></DashboardGate>;
}
