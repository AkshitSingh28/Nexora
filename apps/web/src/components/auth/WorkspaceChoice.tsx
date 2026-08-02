"use client";

import { useRouter, useSearchParams } from "next/navigation";
import { useEffect, useState } from "react";
import { useAuth } from "@/lib/auth-context";
import { saveWorkspacePreferences } from "@/lib/workspace";

function safeNext(raw: string | null) {
  if (raw?.startsWith("/") && !raw.startsWith("//")) {
    if (!raw.startsWith("/organizer")) return raw;
  }
  return "/dashboard";
}

export function WorkspaceChoice() {
  const { user, loading } = useAuth();
  const router = useRouter();
  const search = useSearchParams();
  const [error, setError] = useState("");

  useEffect(() => {
    if (loading) return;
    if (!user) { router.replace(`/login?next=${encodeURIComponent("dashboard")}`); return; }
    let active = true;
    saveWorkspacePreferences(user.uid, ["student"], "student")
      .then(() => { if (active) router.replace(safeNext(search.get("next"))); })
      .catch(() => { if (active) setError("We could not open your student dashboard. Please try again."); });
    return () => { active = false; };
  }, [loading, router, search, user]);

  if (loading) return <div className="auth-content"><p>Loading your Nexora identity…</p></div>;
  if (!user) return null;

  return <div className="auth-content">
    <p className="eyebrow">NEXORA FOR STUDENTS</p>
    <h1>Opening your<br/>dashboard.</h1>
    <p>Your main Nexora account now opens directly into the student experience.</p>
    {error && <p className="auth-message error" role="alert">{error}</p>}
  </div>;
}
