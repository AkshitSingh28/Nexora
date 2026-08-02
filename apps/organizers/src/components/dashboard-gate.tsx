"use client";

import Link from "next/link";
import { useEffect, type ReactNode } from "react";
import { useAuth } from "@/components/auth-provider";

export function DashboardGate({ children }: { children: ReactNode }) {
  const { user, loading, configurationError } = useAuth();
  useEffect(() => { if (!loading && !user && !configurationError) window.location.replace("/signin?next=/dashboard"); }, [configurationError, loading, user]);

  if (configurationError) return <div className="auth-loading"><strong>Organisers authentication is unavailable.</strong><span>{configurationError}</span><Link href="/">Return to public site</Link></div>;
  if (loading || !user) return <div className="auth-loading"><span className="auth-spinner" /><strong>Opening your organiser workspace…</strong></div>;
  return children;
}
