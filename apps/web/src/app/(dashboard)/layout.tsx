import type { ReactNode } from "react";
// Route-scoped: dashboard.css loads only for dashboard routes. Page-specific
// stylesheets (discover/freelance/track/my-profile) are imported per-page.
import "@/styles/dashboard.css";
import "@/styles/buttons.css";
import "@/styles/dialog.css";
import { DashboardShell } from "@/components/dashboard/DashboardShell";

export default function DashboardLayout({ children }: { children: ReactNode }) {
  return <DashboardShell>{children}</DashboardShell>;
}
