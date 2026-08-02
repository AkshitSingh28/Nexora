import Link from "next/link";

// Global marketing footer. Single source of truth (was copy-pasted per page).
export function PublicFooter() {
  return (
    <footer className="footer">
      <div className="container">
        <div className="footer-grid">
          <div className="footer-brand">
            <Link
              href="/"
              className="brand"
              style={{ display: "inline-flex", alignItems: "center", gap: 12, fontWeight: 700, letterSpacing: "0.1em", color: "#fff", textDecoration: "none", marginBottom: 24 }}
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src="/assets/nav-logo.png"
                alt="Nexora Logo"
                style={{ width: 28, height: 28, objectFit: "contain", mixBlendMode: "screen" }}
              />
              NEXORA
            </Link>
            <p className="footer-desc">
              One feed for student opportunities — aggregated daily from Devpost, Kaggle,
              Codeforces, Adzuna and more — with an application tracker and a profile that
              proves your work.
            </p>
            <a
              className="footer-store-badge"
              href="https://play.google.com/store/apps/details?id=com.linktechnologies.nexora"
              target="_blank"
              rel="noopener noreferrer"
              aria-label="Get Nexora on Google Play"
            >
              <svg width="22" height="24" viewBox="0 0 512 512" fill="currentColor" aria-hidden="true">
                <path d="M47 0C34 6.8 25.3 19.2 25.3 35.3v441.3c0 16.1 8.7 28.5 21.7 35.3l256.6-256L47 0z" />
                <path d="M385.4 174.2L104.6 13l220.7 221.3 60.1-60.1z" />
                <path d="M472.2 225.6l-58.9-34.1-65.7 64.5 65.7 64.5 60.1-34.1c18-14.3 18-46.5-1.2-60.8z" />
                <path d="M104.6 499l280.8-161.2-60.1-60.1L104.6 499z" />
              </svg>
              <span className="footer-store-badge-text">
                <small>GET IT ON</small>
                Google Play
              </span>
            </a>
          </div>

          <div className="footer-col">
            <h4>Opportunities</h4>
            <Link href="/opportunities">Browse all</Link>
            <Link href="/hackathons">Hackathons</Link>
            <Link href="/internships">Internships</Link>
            <Link href="/competitions">Competitions</Link>
            <Link href="/campus-events">Campus events</Link>
            <a href="https://organisers.tonexora.com">For organisers</a>
            <Link href="/sources">Sources</Link>
            <Link href="/how-it-works">How it works</Link>
            <Link href="/gmail-tracker">Gmail tracker</Link>
          </div>

          <div className="footer-col">
            <h4>Company</h4>
            <Link href="/about">About us</Link>
            <Link href="/roadmap">Roadmap</Link>
            <Link href="/changelog">Changelog</Link>
            <Link href="/beta">Open beta</Link>
            <Link href="/resources">Guides</Link>
            <Link href="/faq">FAQ</Link>
          </div>

          <div className="footer-col">
            <h4>Legal &amp; support</h4>
            <Link href="/privacy">Privacy Policy</Link>
            <Link href="/terms">Terms of Service</Link>
            <Link href="/trust">Trust &amp; Safety</Link>
            <Link href="/support">Support</Link>
            <Link href="/contact">Contact us</Link>
          </div>
        </div>

        <div className="footer-bottom">
          <div>&copy; 2026 Provaris. All rights reserved.</div>
          <div style={{ display: "flex", gap: 16 }}>
            <a href="#" style={{ color: "var(--text-dim)" }} aria-label="Twitter">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M23 3a10.9 10.9 0 0 1-3.14 1.53 4.48 4.48 0 0 0-7.86 3v1A10.66 10.66 0 0 1 3 4s-4 9 5 13a11.64 11.64 0 0 1-7 2c9 5 20 0 20-11.5a4.5 4.5 0 0 0-.08-.83A7.72 7.72 0 0 0 23 3z" />
              </svg>
            </a>
            <a href="#" style={{ color: "var(--text-dim)" }} aria-label="Instagram">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <rect x="2" y="2" width="20" height="20" rx="5" ry="5" />
                <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z" />
                <line x1="17.5" y1="6.5" x2="17.51" y2="6.5" />
              </svg>
            </a>
            <a href="#" style={{ color: "var(--text-dim)" }} aria-label="LinkedIn">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z" />
                <rect x="2" y="9" width="4" height="12" />
                <circle cx="4" cy="4" r="2" />
              </svg>
            </a>
          </div>
        </div>
      </div>
    </footer>
  );
}
