import { ContentPage } from "@/components/public/ContentPage";

export const metadata = { title: "Nexora | Support Center" };

export default function SupportPage() {
  return (
    <ContentPage title="Support Center">
      <p>
        We&apos;re here to help. Whether you&apos;re a student looking for profile assistance, or an
        organizer trying to scale your event, our team is ready to jump in.
      </p>
      <h2>Get in Touch</h2>
      <p>
        <strong>General Inquiries:</strong>
        <br />
        hello@tonexora.com
      </p>
      <p>
        <strong>Organizer Support:</strong>
        <br />
        organizers@tonexora.com
      </p>
      <p>
        <strong>Security &amp; Vulnerability Reporting:</strong>
        <br />
        security@tonexora.com
      </p>
      <h2>Gmail Auto Tracker Support</h2>
      <p>
        If you use Gmail Auto Tracker in the Nexora mobile app, you can disable Auto Tracker,
        disconnect Gmail, review detected tracker items, update their status, or delete them from your
        application pipeline at any time inside the app.
      </p>
      <p>
        For Gmail permission, privacy, or data deletion questions, contact us at{" "}
        <strong>security@tonexora.com</strong> or use the account deletion controls in your Nexora
        account.
      </p>

      <div style={{ marginTop: 48, padding: 32, background: "var(--bg-main)", border: "1px solid var(--border-strong)", borderRadius: "var(--radius-md)" }}>
        <h3 style={{ marginTop: 0 }}>Need immediate help?</h3>
        <p style={{ marginBottom: 24 }}>
          Join our Discord community. Our engineering team and community moderators are active 24/7.
        </p>
        <button className="btn btn-login" style={{ borderColor: "var(--brand-blue)", color: "var(--brand-blue)" }}>
          Join Discord Server
        </button>
      </div>
    </ContentPage>
  );
}
