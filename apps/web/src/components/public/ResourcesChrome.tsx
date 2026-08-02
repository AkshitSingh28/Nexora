import Link from "next/link";
import type { ReactNode } from "react";

// Shared nx-* header/footer chrome for the resources section.
export function ResourcesChrome({ children }: { children: ReactNode }) {
  return (
    <>
      <header className="nx-nav-wrap">
        <div className="nx-nav nx-shell">
          <Link className="nx-brand" href="/" aria-label="Nexora home">
            <span className="nx-brand-mark" aria-hidden="true">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src="/assets/nexora-logo-light.png" alt="" />
            </span>
            <span>Nexora</span>
          </Link>
          <nav className="nx-links" aria-label="Primary">
            <Link href="/opportunities">Opportunities</Link>
            <Link href="/hackathons">Hackathons</Link>
            <Link href="/internships">Internships</Link>
            <Link href="/freelance">Freelance</Link>
            <Link href="/resources" aria-current="page">
              Resources
            </Link>
          </nav>
          <div className="nx-actions">
            <Link className="nx-btn-ghost" href="/login">
              Sign In
            </Link>
            <Link className="nx-btn" href="/register">
              Get Started
            </Link>
          </div>
        </div>
      </header>
      <main className="nx-shell">{children}</main>
      <footer className="nx-footer nx-shell">
        <div>
          <strong>Nexora</strong>
          <span>Student opportunity guides by Provaris.</span>
        </div>
        <nav>
          <Link href="/opportunities">Opportunities</Link>
          <Link href="/privacy">Privacy</Link>
          <Link href="/support">Support</Link>
        </nav>
      </footer>
    </>
  );
}
