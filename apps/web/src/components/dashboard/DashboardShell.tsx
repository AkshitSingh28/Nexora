"use client";

// Dashboard chrome + auth guard. Mirrors the .dashboard-layout structure from
// the original dashboard.html and gates access on a verified Firebase session
// (the legacy pages redirected unauthenticated users to login).
import { useRouter } from "next/navigation";
import { useEffect, useRef, type ReactNode } from "react";
import { useAuth } from "@/lib/auth-context";
import { DashboardSidebar } from "@/components/dashboard/DashboardSidebar";
import { DashboardMobileNav } from "@/components/dashboard/DashboardMobileNav";
import { DashboardTopHeader } from "@/components/dashboard/DashboardTopHeader";
import { DashboardDataProvider } from "@/lib/dashboard/DashboardData";
import { DialogProvider } from "@/components/dashboard/DialogProvider";
import { markLastActiveWorkspace, saveWorkspacePreferences, useWorkspacePreferences } from "@/lib/workspace";

// Dev-only preview switch: when set in development, the auth guard is bypassed
// so dashboard pages can be viewed/screenshotted without credentials. Never
// active in production (the guard stays enforced).
const PREVIEW =
  process.env.NODE_ENV !== "production" && process.env.NEXT_PUBLIC_PREVIEW_DASHBOARD === "1";

export function DashboardShell({ children }: { children: ReactNode }) {
  const { user, loading } = useAuth();
  const router = useRouter();
  const { preferences, loading: workspaceLoading } = useWorkspacePreferences(user);
  const marked = useRef(false);
  const initializedStudent = useRef(false);

  useEffect(() => {
    if (PREVIEW) return;
    if (!loading && !user) router.replace("/login");
  }, [loading, user, router]);

  useEffect(() => {
    if (PREVIEW || loading || workspaceLoading || !user || !preferences) return;
    if (!preferences.accountModes.length) {
      if (!initializedStudent.current) {
        initializedStudent.current = true;
        void saveWorkspacePreferences(user.uid, ["student"], "student");
      }
      return;
    }
    if (!preferences.accountModes.includes("student")) {
      if (!initializedStudent.current) {
        initializedStudent.current = true;
        void saveWorkspacePreferences(user.uid, ["student"], "student");
      }
      return;
    }
    if (!marked.current && preferences.lastActiveWorkspace !== "student") {
      marked.current = true;
      void markLastActiveWorkspace(user.uid, "student");
    }
  }, [loading, workspaceLoading, user, preferences, router]);

  if (!PREVIEW && (loading || workspaceLoading || !user || !preferences?.accountModes.includes("student"))) {
    return (
      <div
        style={{
          minHeight: "100vh",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          color: "var(--text-muted, #888)",
          background: "var(--bg-main, #060606)",
        }}
      >
        Loading your workspace…
      </div>
    );
  }

  return (
    <DashboardDataProvider>
      <DialogProvider>
        <div className="dashboard-layout">
          <DashboardSidebar />
          <main className="main-content">
            <DashboardTopHeader />
            {children}
          </main>
          <DashboardMobileNav />
        </div>
      </DialogProvider>
    </DashboardDataProvider>
  );
}
