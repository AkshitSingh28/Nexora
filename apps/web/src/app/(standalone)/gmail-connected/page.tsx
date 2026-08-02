import Link from "next/link";

export const metadata = { title: "Auto Tracker Connected — Nexora" };

// Ported from gmail-connected.html: the Gmail Auto Tracker OAuth confirmation
// screen. Uses the shared standalone dark-card styling.
export default function GmailConnectedPage() {
  return (
    <main className="verify-shell">
      <section className="verify-card">
        <div className="verify-logo">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/nav-logo.png" alt="Nexora" />
          NEXORA
        </div>
        <div className="verify-icon">✓</div>
        <h1 className="verify-title">Auto Tracker connected</h1>
        <p className="verify-copy">
          Your Gmail account is connected to Nexora Auto Tracker. Return to the Nexora app to review
          detected application updates. Auto Tracker is read-only, opt-in, and can be disconnected any
          time from Settings.
        </p>
        <div className="verify-actions">
          <Link className="verify-button primary" href="/dashboard">
            Return to Nexora
          </Link>
          <Link className="verify-button secondary" href="/settings">
            Manage Auto Tracker
          </Link>
        </div>
      </section>
    </main>
  );
}
