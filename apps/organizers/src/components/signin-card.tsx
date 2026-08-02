"use client";

import { ArrowLeft, ArrowRight, Check, CircleUserRound, Eye, EyeOff, ShieldCheck } from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { FormEvent, useState } from "react";
import { useAuth } from "@/components/auth-provider";

export function SigninCard({ initialMode = "signin", nextPath = "/dashboard" }: { initialMode?: "signin" | "signup"; nextPath?: string }) {
  const { signIn, signUp, signInWithGoogle, resetPassword, configurationError } = useAuth();
  const [mode, setMode] = useState(initialMode);
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [email, setEmail] = useState("");

  const messageFor = (reason: unknown) => {
    const message = reason instanceof Error ? reason.message : "Authentication failed.";
    if (message.includes("auth/invalid-credential")) return "The email or password is incorrect.";
    if (message.includes("auth/email-already-in-use")) return "An account already exists for this email.";
    if (message.includes("auth/popup-closed")) return "Google sign-in was closed before it finished.";
    return message.replace(/^Firebase: /, "");
  };

  const finish = () => window.location.assign(nextPath.startsWith("/") && !nextPath.startsWith("//") ? nextPath : "/dashboard");

  const submit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault(); setLoading(true); setError(""); setNotice("");
    const data = new FormData(event.currentTarget);
    try { if (mode === "signup") await signUp(String(data.get("organisation") || ""), email, String(data.get("password") || "")); else await signIn(email, String(data.get("password") || "")); finish(); }
    catch (reason) { setError(messageFor(reason)); setLoading(false); }
  };

  const google = async () => { setLoading(true); setError(""); try { await signInWithGoogle(); finish(); } catch (reason) { setError(messageFor(reason)); setLoading(false); } };
  const forgot = async () => { setError(""); setNotice(""); try { await resetPassword(email); setNotice("Password reset email sent."); } catch (reason) { setError(messageFor(reason)); } };

  return (
    <main className="signin-page">
      <section className="signin-story">
        <Link className="signin-brand" href="/"><Image src="/nexora-logo.png" alt="Nexora" width={42} height={42} /><span><strong>Nexora</strong><small>Organisers</small></span></Link>
        <div><span className="signin-kicker">YOUR EVENTS, IN ONE PLACE</span><h1>Make every decision visible.</h1><p>One workspace for the registrations, payments, attendance and records behind your campus events.</p><ul><li><Check size={16} /> Know where every registration stands</li><li><Check size={16} /> Verify payments before check-in</li><li><Check size={16} /> Publish event pages students can find</li></ul></div>
        <blockquote>Events you publish here appear on tonexora.com and in the Nexora app, and their registrations come straight back to your dashboard.<small>How Nexora Organisers connects</small></blockquote>
      </section>

      <section className="signin-form-side">
        <Link className="back-home" href="/"><ArrowLeft size={15} /> Back to Nexora Organisers</Link>
        <div className="signin-card">
          <div className="auth-tabs"><button className={mode === "signin" ? "active" : ""} onClick={() => setMode("signin")}>Sign in</button><button className={mode === "signup" ? "active" : ""} onClick={() => setMode("signup")}>Create account</button></div>
          <h2>{mode === "signin" ? "Welcome back" : "Create your organiser workspace"}</h2><p>{mode === "signin" ? "Continue where your program team left off." : "Start with your organisation. Invite operators next."}</p>
          <button className="google-auth" disabled={loading || Boolean(configurationError)} onClick={() => void google()}><CircleUserRound size={17} /> Continue with Google</button>
          <div className="auth-divider"><span>or continue with email</span></div>
          <form onSubmit={submit} className="signin-form">
            {mode === "signup" && <label><span>Your name</span><input name="organisation" required placeholder="e.g. Priya Sharma" /></label>}
            <label><span>Work email</span><input name="email" type="email" required value={email} onChange={event => setEmail(event.target.value)} placeholder="you@organisation.org" autoComplete="email" /></label>
            <label><span>Password</span><div className="password-field"><input name="password" type={showPassword ? "text" : "password"} required minLength={6} placeholder="At least 6 characters" /><button type="button" onClick={() => setShowPassword(value => !value)} aria-label={showPassword ? "Hide password" : "Show password"}>{showPassword ? <EyeOff size={16} /> : <Eye size={16} />}</button></div></label>
            {mode === "signin" && <button className="forgot-password" type="button" onClick={() => void forgot()}>Forgot password?</button>}
            {(error || configurationError) && <div className="auth-error">{error || configurationError}</div>}
            {notice && <div className="auth-notice">{notice}</div>}
            <button className="auth-submit" disabled={loading || Boolean(configurationError)}>{loading ? "Opening workspace…" : mode === "signin" ? "Sign in to workspace" : "Create account"}{!loading && <ArrowRight size={16} />}</button>
          </form>
          <div className="demo-note"><ShieldCheck size={15} /><span><strong>Secure organiser workspace</strong> Access and saved changes are tied to your verified Firebase identity.</span></div>
        </div>
      </section>
    </main>
  );
}
