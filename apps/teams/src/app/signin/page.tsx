"use client";

import { ArrowLeft, ArrowRight, Check, CircleUserRound, Eye, EyeOff, ShieldCheck } from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { Suspense, useState, type FormEvent } from "react";
import { useAuth } from "@/components/auth-provider";
import { safeInternalPath } from "@/lib/navigation";

function SignInForm() {
  const searchParams = useSearchParams();
  const {
    signIn,
    signUp,
    signInWithGoogle,
    resetPassword,
    demoMode,
    configurationError
  } = useAuth();
  const [mode, setMode] = useState<"signin" | "signup">(
    searchParams.get("mode") === "signup" ? "signup" : "signin"
  );
  const [showPassword, setShowPassword] = useState(false);
  const [email, setEmail] = useState("");
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const nextPath = safeInternalPath(searchParams.get("next"));

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setNotice("");
    setSubmitting(true);
    const data = new FormData(event.currentTarget);
    try {
      if (mode === "signup") {
        await signUp(String(data.get("name")), String(data.get("email")), String(data.get("password")));
      } else {
        await signIn(String(data.get("email")), String(data.get("password")));
      }
      window.location.assign(nextPath);
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "We could not sign you in.");
      setSubmitting(false);
    }
  }

  async function google() {
    setError("");
    setNotice("");
    setSubmitting(true);
    try {
      await signInWithGoogle();
      window.location.assign(nextPath);
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "Google sign-in failed.");
      setSubmitting(false);
    }
  }

  async function requestPasswordReset() {
    setError("");
    setNotice("");
    setSubmitting(true);
    try {
      await resetPassword(email);
      setNotice("Password reset instructions have been sent if this account exists.");
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "Password reset could not be started.");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <main className="signin-page">
      <section className="signin-story">
        <Link className="signin-brand" href="/">
          <Image src="/nexora-logo.png" alt="Nexora" width={42} height={42} />
          <span><strong>Nexora</strong><small>Teams</small></span>
        </Link>
        <div>
          <span className="signin-kicker">YOUR TEAM, IN ONE PLACE</span>
          <h1>Make every contribution visible.</h1>
          <p>One workspace for the work, decisions, money and proof behind your student project.</p>
          <ul>
            <li><Check size={16} /> Know what every teammate owns</li>
            <li><Check size={16} /> Never lose a decision in chat</li>
            <li><Check size={16} /> Publish the final project story</li>
          </ul>
        </div>
        <blockquote>
          “We stopped asking where the latest file was and started focusing on the prototype.”
          <small>Illustrative AeroSense product sample</small>
        </blockquote>
      </section>

      <section className="signin-form-side">
        <Link className="back-home" href="/"><ArrowLeft size={15} /> Back to Nexora Teams</Link>
        <div className="signin-card">
          <div className="auth-tabs">
            <button className={mode === "signin" ? "active" : ""} onClick={() => setMode("signin")}>Sign in</button>
            <button className={mode === "signup" ? "active" : ""} onClick={() => setMode("signup")}>Create account</button>
          </div>
          <h2>{mode === "signin" ? "Welcome back" : "Create your team workspace"}</h2>
          <p>{mode === "signin" ? "Continue where your team left off." : "Start with your identity. Invite teammates next."}</p>

          <button className="google-auth" onClick={google} disabled={submitting}>
            <CircleUserRound size={17} /> Continue with Google
          </button>
          <div className="auth-divider"><span>or continue with email</span></div>

          <form onSubmit={submit} className="signin-form">
            {mode === "signup" && (
              <label><span>Full name</span><input name="name" required placeholder="Your name" autoComplete="name" /></label>
            )}
            <label>
              <span>College or personal email</span>
              <input
                name="email"
                type="email"
                required
                placeholder="you@college.edu"
                autoComplete="email"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
              />
            </label>
            <label>
              <span>Password</span>
              <div className="password-field">
                <input name="password" type={showPassword ? "text" : "password"} required minLength={6} placeholder="At least 6 characters" autoComplete={mode === "signin" ? "current-password" : "new-password"} />
                <button type="button" onClick={() => setShowPassword((visible) => !visible)} aria-label={showPassword ? "Hide password" : "Show password"}>
                  {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </label>
            {mode === "signin" && (
              <button
                className="forgot-password"
                type="button"
                onClick={requestPasswordReset}
                disabled={submitting}
              >
                Forgot password?
              </button>
            )}
            {error && <div className="auth-error">{error}</div>}
            {notice && <div className="auth-notice" role="status">{notice}</div>}
            <button className="auth-submit" disabled={submitting}>
              {submitting ? "Opening workspace…" : mode === "signin" ? "Sign in to workspace" : "Create account"}
              {!submitting && <ArrowRight size={16} />}
            </button>
          </form>

          <div className="demo-note">
            <ShieldCheck size={15} />
            <span>
              <strong>{configurationError ? "Configuration required" : demoMode ? "Preview mode" : "Private team workspace"}</strong>
              {configurationError
                ? ` ${configurationError}`
                : demoMode
                  ? " Any valid email and 6-character password opens the local demo."
                  : " Your account and team data are protected by Firebase Authentication and role-based access."}
            </span>
          </div>
        </div>
      </section>
    </main>
  );
}

export default function SignInPage() {
  return <Suspense><SignInForm /></Suspense>;
}
