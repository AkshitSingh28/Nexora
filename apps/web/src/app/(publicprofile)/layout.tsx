import type { ReactNode } from "react";
// Public profile pages are NOT auth-guarded (recruiter-facing). Light theme from
// dashboard.css + the profile-specific classes.
import "@/styles/dashboard.css";
import "@/styles/profile-public.css";

export default function PublicProfileLayout({ children }: { children: ReactNode }) {
  return <>{children}</>;
}
