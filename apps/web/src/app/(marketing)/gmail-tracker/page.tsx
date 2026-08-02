import Link from "next/link";
import { SectionShell } from "@/components/public/sections/SectionShell";
import { CtaBand } from "@/components/public/sections/CtaBand";
import { GmailTrackerDemo } from "@/components/public/sections/GmailTrackerDemo";

export const metadata = {
  title: "Nexora | Gmail Auto-Tracker",
  description:
    "Nexora's opt-in, read-only Gmail Auto-Tracker reads confirmation emails and moves the right application to the right stage — automatically. No manual updates.",
};

export default function GmailTrackerPage() {
  return (
    <main>
      {/* HERO — intro + a soft mail-blue glow behind it. */}
      <section className="hero container gt-hero-glow" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">Gmail Auto-Tracker</div>
          <h1>Stop updating your tracker by hand.</h1>
          <p style={{ marginTop: 16 }}>
            Connect Gmail once and Nexora reads the confirmation, interview, and
            offer emails you already receive — then moves the matching application
            to the right stage for you. Opt-in, read-only, subject lines only.
          </p>
          <div className="nx-cta-actions" style={{ marginTop: 24 }}>
            <Link href="/register" className="btn btn-login">
              Try it free →
            </Link>
            <Link href="/features" className="btn btn-login">
              See all features
            </Link>
          </div>
        </div>
      </section>

      {/* THE MOCK — self-running demo of an email advancing the pipeline. */}
      <SectionShell
        kicker="Live demo"
        heading="Watch it read one email"
        sub="This is a mock, but the keyword rules are the exact ones the real scanner uses. Tap the dots to step through each email yourself."
      >
        <GmailTrackerDemo />
      </SectionShell>

      {/* HOW IT WORKS — three plain-language steps. */}
      <SectionShell
        kicker="How it works"
        heading="Three steps, then it's automatic"
        align="left"
      >
        <div className="gt-steps">
          <div className="gt-step reveal">
            <div className="gt-step-num">1</div>
            <h3>Connect Gmail</h3>
            <p>
              A one-time, read-only connection set up in the Nexora mobile app.
              Nexora can read message subjects and senders — never send, delete,
              or change anything.
            </p>
          </div>
          <div className="gt-step reveal">
            <div className="gt-step-num">2</div>
            <h3>Nexora scans quietly</h3>
            <p>
              On a schedule, the server checks new mail for application signals —
              “received”, “assessment”, “interview”, “selected” — and matches them
              to opportunities you&apos;re tracking.
            </p>
          </div>
          <div className="gt-step reveal">
            <div className="gt-step-num">3</div>
            <h3>Your board updates</h3>
            <p>
              The matching card jumps to Applied, Interview, or Offer, and you get
              a notification. You can trigger a scan yourself any time with
              “Scan now”.
            </p>
          </div>
        </div>
      </SectionShell>

      {/* PRIVACY — the trust story, front and centre. */}
      <SectionShell
        kicker="Privacy first"
        heading="Read-only, opt-in, and yours to revoke"
        align="left"
      >
        <div className="gt-privacy">
          <div className="gt-privacy-card reveal">
            <svg className="gt-privacy-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <rect x="3" y="11" width="18" height="11" rx="2" />
              <path d="M7 11V7a5 5 0 0 1 10 0v4" />
            </svg>
            <div>
              <strong>Read-only access</strong>
              <span>Nexora can never send, reply to, or delete an email. Ever.</span>
            </div>
          </div>
          <div className="gt-privacy-card reveal">
            <svg className="gt-privacy-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
              <path d="M14 2v6h6M16 13H8M16 17H8M10 9H8" />
            </svg>
            <div>
              <strong>Subject lines only</strong>
              <span>Only subjects and senders are scanned for signals — not the body of your mail.</span>
            </div>
          </div>
          <div className="gt-privacy-card reveal">
            <svg className="gt-privacy-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <path d="M18 6 6 18M6 6l12 12" />
            </svg>
            <div>
              <strong>Disconnect anytime</strong>
              <span>One tap in Settings stops all scanning and removes access immediately.</span>
            </div>
          </div>
          <div className="gt-privacy-card reveal">
            <svg className="gt-privacy-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <path d="M9 12l2 2 4-4" />
              <path d="M21 12c0 4.97-4.03 9-9 9s-9-4.03-9-9 4.03-9 9-9c1.66 0 3.22.45 4.56 1.24" />
            </svg>
            <div>
              <strong>Fully opt-in</strong>
              <span>Off by default. Nothing is scanned until you turn it on yourself.</span>
            </div>
          </div>
        </div>
      </SectionShell>

      <CtaBand
        heading="Let your inbox do the tracking"
        sub="Connect Gmail once and never drag a card between stages again — free while in beta."
        primaryHref="/register"
        primaryLabel="Create free account"
        secondaryHref="/how-it-works"
        secondaryLabel="See how Nexora works"
      />
    </main>
  );
}
