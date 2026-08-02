import { ContentPage } from "@/components/public/ContentPage";

export const metadata = { title: "Nexora | Trust & Safety" };

const safetyCards = [
  {
    title: "Verified email before access",
    icon: (
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <path d="M9 12l2 2 4-4" />
        <path d="M12 3l7 4v5c0 4.5-3 8-7 9-4-1-7-4.5-7-9V7l7-4z" />
      </svg>
    ),
    body: "Every account must confirm its email address before reaching the dashboard. Unverified sessions are signed out automatically, which keeps throwaway and impersonation accounts out of the community.",
  },
  {
    title: "Reviews tied to real work",
    icon: (
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <path d="M12 2l2.4 7.4H22l-6 4.6 2.3 7.4-6.3-4.6L5.7 21 8 14 2 9.4h7.6z" />
      </svg>
    ),
    body: "You can only review someone after a completed engagement between you — a finished service request or a completed gig application. This rule is enforced on our servers, so star ratings reflect genuine collaborations, not drive-by reviews.",
  },
  {
    title: "Block & report, anywhere",
    icon: (
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <circle cx="12" cy="12" r="10" />
        <line x1="4.9" y1="4.9" x2="19.1" y2="19.1" />
      </svg>
    ),
    body: "From any profile or message thread you can block a user or report content. Blocked users disappear from your inbox, and reports go straight to our moderation queue for review.",
  },
  {
    title: "Your data stays yours",
    icon: (
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <rect x="3" y="11" width="18" height="11" rx="2" />
        <path d="M7 11V7a5 5 0 0 1 10 0v4" />
      </svg>
    ),
    body: "Public profiles never expose your email or phone number. Gmail Auto-Tracker is fully opt-in, read-only, and never sold, shared with recruiters, or shown on your profile — and you can disconnect it at any time.",
  },
];

export default function TrustPage() {
  return (
    <ContentPage title="Trust & Safety" reveal={false}>
      <p style={{ marginBottom: 28 }}>
        Every safety measure below is live in the product today. Tap a card to see how it works.
      </p>
      <div data-acc-scope style={{ marginBottom: 44 }}>
        {safetyCards.map((c) => (
          <div className="safety-card acc-item" key={c.title}>
            <div className="acc-head">
              <span className="acc-head-icon">
                <span className="safety-badge">{c.icon}</span>
                {c.title}
              </span>
              <span className="acc-chevron">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M6 9l6 6 6-6" />
                </svg>
              </span>
            </div>
            <div className="acc-body">
              <p style={{ margin: 0 }}>{c.body}</p>
            </div>
          </div>
        ))}
      </div>

      <p>
        Your trust is our most valuable asset. When you use Nexora to find opportunities and build
        your profile, you need absolute certainty that the data is accurate and your information is
        secure.
      </p>
      <h2>Verified Opportunities</h2>
      <p>
        We hate spam, ghost listings, and predatory internships as much as you do. That&apos;s why
        every single listing on Nexora goes through a rigorous curation process:
      </p>
      <ul>
        <li>
          <strong>Manual Review:</strong> Our team verifies the identity of the organizing body for
          every hackathon and competition.
        </li>
        <li>
          <strong>Quality Thresholds:</strong> We do not allow unpaid internships or
          &quot;exposure-only&quot; gigs on the platform. If it&apos;s on Nexora, it&apos;s worth your
          time.
        </li>
        <li>
          <strong>Real-time Expiry:</strong> Deadlines are hard-coded. You will never see an
          opportunity that closed two weeks ago.
        </li>
      </ul>
      <h2>Protecting Your Data</h2>
      <p>
        Your builder profile contains your resume, your GitHub, and your contact information. We treat
        it like a vault.
      </p>
      <ul>
        <li>
          <strong>Zero Selling:</strong> We do not sell your personal data to third-party recruiters
          without your explicit, opt-in consent for specific talent matching programs.
        </li>
        <li>
          <strong>End-to-End Security:</strong> Your data is encrypted at rest and in transit using
          industry-standard protocols.
        </li>
        <li>
          <strong>Granular Privacy:</strong> You control what is public. Want to hide your email on
          your public profile but show your projects? It&apos;s a single toggle in your dashboard.
        </li>
      </ul>
      <h2>Gmail Auto Tracker Controls</h2>
      <p>
        Auto Tracker is optional and exists only to help students keep their private application
        pipeline updated. When enabled, Nexora looks for Gmail signals related to applications,
        registrations, interviews, deadlines, and outcomes. Users can choose signal types, review
        detected items, change statuses, delete items from the pipeline, and disable or disconnect
        Auto Tracker anytime.
      </p>
      <p>
        Gmail data is not sold, not used for advertising, not shared with organizers or recruiters,
        and not made public on a profile unless the user manually adds information themselves.
      </p>
      <h2>Verifiable Proof</h2>
      <p>
        When you win a hackathon listed on Nexora, we issue cryptographic proof of your victory
        directly to your profile. No one can fake a Nexora credential.
      </p>
    </ContentPage>
  );
}
