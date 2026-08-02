"use client";

// Ported from verify-email.html + verify-email.js: reads the Firebase action
// code from the URL and applies it, then shows the success/error state.
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useEffect, useState } from "react";
import { applyActionCode } from "firebase/auth";
import { auth } from "@/lib/firebase/client";

type State = "verifying" | "success" | "error";

export function VerifyEmailClient() {
  const params = useSearchParams();
  const [state, setState] = useState<State>("verifying");

  useEffect(() => {
    const oobCode = params.get("oobCode");
    const mode = params.get("mode");
    if (!oobCode || (mode && mode !== "verifyEmail")) {
      // Landed here without a code (e.g. "please verify" prompt after signup).
      setState("verifying");
      return;
    }
    applyActionCode(auth, oobCode)
      .then(() => setState("success"))
      .catch(() => setState("error"));
  }, [params]);

  const copy =
    state === "success"
      ? "Your email is verified. You can now sign in and open your dashboard."
      : state === "error"
        ? "This verification link is invalid or has expired. Request a new link from the login screen."
        : "Please wait while Nexora confirms your email verification link.";
  const title =
    state === "success" ? "Email verified" : state === "error" ? "Verification failed" : "Verifying email";
  const icon = state === "success" ? "✓" : state === "error" ? "!" : "…";

  return (
    <main className="verify-shell">
      <section className={`verify-card${state === "error" ? " verify-state-error" : ""}`} aria-live="polite">
        <div className="verify-logo">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/nav-logo.png" alt="Nexora" />
          NEXORA
        </div>
        <div className="verify-icon">{icon}</div>
        <h1 className="verify-title">{title}</h1>
        <p className="verify-copy">{copy}</p>
        <div className="verify-actions">
          {state === "success" && (
            <Link className="verify-button primary" href="/login">
              Continue to login
            </Link>
          )}
          <Link className="verify-button secondary" href="/">
            Back to Nexora
          </Link>
        </div>
      </section>
    </main>
  );
}
