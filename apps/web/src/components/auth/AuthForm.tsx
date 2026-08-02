"use client";

// Login + register form, porting auth.js behavior (validation, email
// verification gating, provider sign-in, ?next= redirect) onto the helpers in
// auth-context. The markup mirrors login.html / register.html.
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useState } from "react";
import {
  cleanAuthError,
  loginWithEmail,
  loginWithProvider,
  passwordPolicyMessage,
  resolvedPostAuthDestination,
  registerWithEmail,
  resetPassword,
  strongPassword,
  validEmail,
} from "@/lib/auth-context";

export function AuthForm({ mode }: { mode: "login" | "register" }) {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [status, setStatus] = useState<{ msg: string; error: boolean } | null>(null);
  const [resetMsg, setResetMsg] = useState<{ msg: string; error: boolean } | null>(null);
  const [busy, setBusy] = useState(false);

  const onSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const form = e.currentTarget;
    const data = new FormData(form);
    const email = String(data.get("email") || "").trim();
    const password = String(data.get("password") || "");

    if (mode === "register") {
      const name = String(data.get("name") || "").trim();
      if (!name) return setStatus({ msg: "Enter your name to create your Nexora account.", error: true });
      if (!email || !validEmail(email)) return setStatus({ msg: "Enter a valid email address.", error: true });
      if (!strongPassword(password)) return setStatus({ msg: passwordPolicyMessage, error: true });
      setBusy(true);
      setStatus({ msg: "Creating account...", error: false });
      try {
        await registerWithEmail(name, email, password);
        form.reset();
        setStatus({ msg: "Account created. We sent a verification email. Verify your email, then sign in.", error: false });
      } catch (err) {
        setStatus({ msg: cleanAuthError(err), error: true });
      } finally {
        setBusy(false);
      }
      return;
    }

    if (!email || !validEmail(email)) return setStatus({ msg: "Enter a valid email address.", error: true });
    if (!password) return setStatus({ msg: "Enter your password.", error: true });
    setBusy(true);
    setStatus({ msg: "Logging in...", error: false });
    try {
      const verified = await loginWithEmail(email, password);
      if (!verified) {
        setStatus({ msg: "Email verification is required. We sent a verification email again.", error: true });
        return;
      }
      setStatus({ msg: "Email verified. Opening dashboard...", error: false });
      router.push(await resolvedPostAuthDestination(searchParams.toString()));
    } catch (err) {
      setStatus({ msg: cleanAuthError(err), error: true });
    } finally {
      setBusy(false);
    }
  };

  const onProvider = async (provider: "google" | "github") => {
    setBusy(true);
    setStatus({ msg: `Opening ${provider === "github" ? "GitHub" : "Google"} sign in...`, error: false });
    try {
      const verified = await loginWithProvider(provider);
      if (!verified) {
        setStatus({ msg: "Email verification is required before dashboard access. Check your inbox.", error: true });
        return;
      }
      router.push(await resolvedPostAuthDestination(searchParams.toString()));
    } catch (err) {
      setStatus({ msg: cleanAuthError(err), error: true });
    } finally {
      setBusy(false);
    }
  };

  const onReset = async () => {
    const input = document.querySelector<HTMLInputElement>('input[name="email"]');
    const email = String(input?.value || "").trim();
    if (!email) {
      setResetMsg({ msg: "Enter your email first, then click reset password.", error: true });
      input?.focus();
      return;
    }
    try {
      setResetMsg({ msg: "Sending password reset email...", error: false });
      await resetPassword(email);
      setResetMsg({ msg: "Password reset email sent. Check your inbox.", error: false });
    } catch (err) {
      setResetMsg({ msg: cleanAuthError(err), error: true });
    }
  };

  return (
    <form className="auth-content" data-auth-form={mode} onSubmit={onSubmit}>
      <h1>
        Build your
        <br />
        proof.
      </h1>

      <button type="button" className="sso-btn" onClick={() => onProvider("google")} disabled={busy}>
        <svg viewBox="0 0 24 24" fill="currentColor">
          <path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4" />
          <path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853" />
          <path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" fill="#FBBC05" />
          <path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335" />
        </svg>
        Continue with Google
      </button>
      <button type="button" className="sso-btn" onClick={() => onProvider("github")} disabled={busy}>
        <svg viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 2C6.48 2 2 6.48 2 12c0 4.42 2.87 8.17 6.84 9.5.5.09.66-.22.66-.48v-1.7c-2.78.6-3.37-1.34-3.37-1.34-.45-1.16-1.11-1.47-1.11-1.47-.91-.62.07-.61.07-.61 1 .07 1.53 1.03 1.53 1.03.89 1.53 2.34 1.09 2.91.83.09-.65.35-1.09.63-1.34-2.22-.25-4.56-1.11-4.56-4.94 0-1.09.39-1.98 1.03-2.68-.1-.25-.45-1.27.1-2.65 0 0 .84-.27 2.75 1.02.8-.22 1.65-.33 2.5-.34.85 0 1.7.12 2.5.34 1.91-1.29 2.75-1.02 2.75-1.02.55 1.38.2 2.4.1 2.65.64.7 1.03 1.59 1.03 2.68 0 3.84-2.34 4.69-4.57 4.94.36.31.68.92.68 1.85v2.74c0 .27.16.58.67.48A10.01 10.01 0 0 0 22 12c0-5.52-4.48-10-10-10z" />
        </svg>
        Continue with GitHub
      </button>

      <div className="auth-divider">or</div>

      {status && (
        <div
          data-form-status
          data-error={status.error ? "true" : "false"}
          style={{ color: status.error ? "#ff4444" : "var(--text-muted)", fontSize: 14, marginBottom: 12 }}
        >
          {status.msg}
        </div>
      )}

      {mode === "register" && (
        <div className="auth-input-group" style={{ marginBottom: 12 }}>
          <input type="text" name="name" className="auth-input" placeholder="Full name" required />
        </div>
      )}
      <div className="auth-input-group">
        <input type="email" name="email" className="auth-input" placeholder="Email" required />
      </div>
      <div className="auth-input-group" style={{ marginTop: 12 }}>
        <input type="password" name="password" className="auth-input" placeholder="Password" required />
      </div>

      <button type="submit" id="auth-submit" className="btn-auth-submit" disabled={busy}>
        {busy ? "Please wait..." : "Continue"}
      </button>

      {mode === "login" && (
        <>
          <p className="auth-toggle" style={{ marginTop: 12 }}>
            <button
              type="button"
              data-password-reset
              onClick={onReset}
              style={{ background: "none", border: "none", color: "inherit", cursor: "pointer", padding: 0 }}
            >
              Forgot password?
            </button>
          </p>
          {resetMsg && (
            <div
              data-reset-feedback
              style={{ color: resetMsg.error ? "#ff4444" : "var(--text-muted)", fontSize: 13, marginTop: 8 }}
            >
              {resetMsg.msg}
            </div>
          )}
        </>
      )}

      <p className="auth-terms">
        By continuing, you agree to our <Link href="/terms">Terms of Service</Link>,{" "}
        <Link href="/privacy">Privacy Policy</Link>, and <Link href="/privacy#cookies">Cookie Use</Link>.
      </p>

      <p className="auth-toggle">
        {mode === "login" ? (
          <>
            Don&apos;t have an account? <Link href="/register">Sign up</Link>
          </>
        ) : (
          <>
            Already have an account? <Link href="/login">Log in</Link>
          </>
        )}
      </p>
    </form>
  );
}
