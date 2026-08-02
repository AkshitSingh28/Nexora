"use client";

import { useEffect, type ReactNode } from "react";
import Link from "next/link";
import { useAuth } from "./auth-provider";

export function DashboardGate({ children }: { children: ReactNode }) {
  const { user, loading, configurationError } = useAuth();

  useEffect(() => {
    if (!loading && !user && !configurationError) window.location.replace("/signin");
  }, [configurationError, loading, user]);

  if (configurationError) {
    return (
      <div className="auth-loading" role="alert">
        <strong>Nexora Teams is not configured on this deployment.</strong>
        <span>{configurationError}</span>
        <Link className="button button-secondary" href="/">Return to the public page</Link>
      </div>
    );
  }

  if (loading || !user) {
    return (
      <div className="auth-loading">
        <span className="auth-spinner" />
        <strong>Opening your team workspace…</strong>
      </div>
    );
  }

  return children;
}
