"use client";

import {
  AlertTriangle,
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  LogIn,
  ShieldCheck,
  UserPlus
} from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useState } from "react";
import { useAuth } from "@/components/auth-provider";
import { acceptTeamInvitation } from "@/lib/firebase/repository";

type AcceptanceStatus = "idle" | "accepting" | "accepted" | "error";

export function InvitationAcceptance({ invitationId }: { invitationId: string }) {
  const searchParams = useSearchParams();
  const token = searchParams.get("token")?.trim() ?? "";
  const { user, loading, demoMode } = useAuth();
  const [status, setStatus] = useState<AcceptanceStatus>("idle");
  const [message, setMessage] = useState("");
  const returnPath = `/invite/${encodeURIComponent(invitationId)}?token=${encodeURIComponent(token)}`;
  const signInPath = `/signin?next=${encodeURIComponent(returnPath)}`;

  async function accept() {
    if (!user || !token || status === "accepting") return;
    setStatus("accepting");
    setMessage("");
    try {
      if (!demoMode) await acceptTeamInvitation(invitationId, token);
      setStatus("accepted");
      window.setTimeout(() => window.location.replace("/dashboard"), 700);
    } catch (caught) {
      setStatus("error");
      setMessage(caught instanceof Error
        ? caught.message
        : "This invitation could not be accepted.");
    }
  }

  if (loading) {
    return (
      <main className="invitation-page">
        <span className="auth-spinner" />
        <strong>Checking your Nexora Teams session…</strong>
      </main>
    );
  }

  const invalid = !invitationId || !token;

  return (
    <main className="invitation-page">
      <Link className="invitation-brand" href="/">
        <Image src="/nexora-logo.png" alt="Nexora" width={42} height={42} priority />
        <span><strong>Nexora</strong><small>Teams</small></span>
      </Link>

      <section className="invitation-card">
        <span className={`invitation-card-icon ${invalid || status === "error" ? "is-error" : status === "accepted" ? "is-success" : ""}`}>
          {invalid || status === "error"
            ? <AlertTriangle size={24} />
            : status === "accepted"
              ? <CheckCircle2 size={24} />
              : <UserPlus size={24} />}
        </span>
        <p className="invitation-kicker">PRIVATE TEAM INVITATION</p>
        <h1>
          {invalid
            ? "This invitation link is incomplete."
            : status === "accepted"
              ? "You joined the team."
              : "You have been invited to collaborate."}
        </h1>
        <p>
          {invalid
            ? "Ask the team owner to create and share a new invitation link."
            : status === "accepted"
              ? "Opening your Nexora Teams workspace now…"
              : "Accept with the same email address that received the invitation. Your assigned role and responsibility will be added automatically."}
        </p>

        {!invalid && !user && (
          <a className="invitation-primary" href={signInPath}>
            <LogIn size={17} /> Sign in to accept <ArrowRight size={16} />
          </a>
        )}
        {!invalid && user && status !== "accepted" && (
          <>
            <div className="invitation-identity">
              <span>{user.displayName.slice(0, 1).toUpperCase()}</span>
              <div><small>Accepting as</small><strong>{user.displayName}</strong><p>{user.email}</p></div>
            </div>
            {status === "error" && <div className="invitation-error" role="alert">{message}</div>}
            <button
              className="invitation-primary"
              type="button"
              disabled={status === "accepting"}
              onClick={accept}
            >
              <UserPlus size={17} />
              {status === "accepting" ? "Joining workspace…" : "Accept team invitation"}
              {status !== "accepting" && <ArrowRight size={16} />}
            </button>
            <p className="invitation-account-note">
              Not {user.email}? Sign out from the dashboard and reopen this link with the invited account.
            </p>
          </>
        )}

        <div className="invitation-trust">
          <ShieldCheck size={17} />
          <span>
            <strong>Invite-only access</strong>
            <small>This link expires after seven days and can only be accepted once.</small>
          </span>
        </div>
      </section>

      <Link className="invitation-back" href="/"><ArrowLeft size={15} /> Back to Nexora Teams</Link>
    </main>
  );
}
