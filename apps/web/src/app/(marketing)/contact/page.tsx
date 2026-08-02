"use client";

import { SourceMarquee } from "@/components/public/sections/SourceMarquee";

// Ported from contact.html.
export default function ContactPage() {
  return (
    <>
      <main>
        <section className="contact-container">
          <div className="contact-info">
            <h1>Get in touch.</h1>
            <p>
              Whether you&apos;re a student looking for profile assistance, or an organizer trying to
              scale your event, our team is ready to jump in.
            </p>

            <div className="info-block">
              <h3>General Inquiries</h3>
              <p>hello@tonexora.com</p>
            </div>
            <div className="info-block">
              <h3>Organizer Support</h3>
              <p>organizers@tonexora.com</p>
            </div>
            <div className="info-block">
              <h3>Security &amp; Vulnerabilities</h3>
              <p>security@tonexora.com</p>
            </div>

            <div className="discord-card">
              <h3>Need immediate help?</h3>
              <p style={{ fontSize: 14, marginBottom: 24 }}>
                Join our Discord community. Our engineering team and community moderators are active
                24/7.
              </p>
              <button className="btn btn-login" style={{ borderColor: "var(--brand-blue)", color: "var(--brand-blue)" }}>
                Join Discord Server
              </button>
            </div>
          </div>

          <div className="contact-form-card">
            <div className="form-group">
              <label className="form-label">Full Name</label>
              <input type="text" className="form-input" placeholder="Enter your name" />
            </div>
            <div className="form-group">
              <label className="form-label">Email Address</label>
              <input type="email" className="form-input" placeholder="hello@example.com" />
            </div>
            <div className="form-group">
              <label className="form-label">Subject</label>
              <input type="text" className="form-input" placeholder="How can we help?" />
            </div>
            <div className="form-group">
              <label className="form-label">Message</label>
              <textarea className="form-textarea" placeholder="Provide as much detail as possible..." />
            </div>
            <button className="btn-submit" onClick={() => alert("Message sent successfully!")}>
              Send Message
            </button>
          </div>
        </section>
      </main>

      <section className="container" style={{ paddingBottom: "var(--section-y)" }}>
        <SourceMarquee marginTop={40} />
      </section>
    </>
  );
}
