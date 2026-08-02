"use client";

// Global marketing header: grouped dropdown nav (desktop, CSS hover/focus
// driven + Esc to close) and a hamburger panel (mobile, grouped flat links,
// scroll-locked, closes on route change). Restrained styling — the only blue
// in the header is the Sign up CTA.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, useState } from "react";

type NavItem = { href: string; label: string; external?: boolean };

const OPPORTUNITY_LINKS: NavItem[] = [
  { href: "/opportunities", label: "Browse all" },
  { href: "/hackathons", label: "Hackathons" },
  { href: "/internships", label: "Internships" },
  { href: "/competitions", label: "Competitions" },
  { href: "/campus-events", label: "Campus events — register on Nexora" },
  { href: "/research-programs", label: "Research" },
  { href: "/volunteer-opportunities", label: "Volunteer" },
  { href: "/sources", label: "Sources — where listings come from" },
];

const PRODUCT_LINKS: NavItem[] = [
  { href: "https://teams.tonexora.com", label: "Nexora Teams", external: true },
  { href: "https://organisers.tonexora.com", label: "Nexora Organisers", external: true },
  { href: "/gmail-tracker", label: "Gmail Tracker" },
];

const COMPANY_LINKS: NavItem[] = [
  { href: "/about", label: "About" },
  { href: "/roadmap", label: "Roadmap" },
  { href: "/changelog", label: "Changelog" },
  { href: "/beta", label: "Open beta" },
  { href: "/resources", label: "Guides" },
  { href: "/contact", label: "Contact" },
];

function NavItemLink({ item }: { item: NavItem }) {
  return item.external ? <a href={item.href}>{item.label}</a> : <Link href={item.href}>{item.label}</Link>;
}

function DropGroup({ label, links, active = false }: { label: string; links: NavItem[]; active?: boolean }) {
  return (
    <div className="nav-drop">
      <button className={`nav-drop-btn${active ? " active" : ""}`} aria-haspopup="true">
        {label}
        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M6 9l6 6 6-6" />
        </svg>
      </button>
      <div className="nav-drop-panel">
        {links.map((item) => <NavItemLink item={item} key={item.href} />)}
      </div>
    </div>
  );
}

export function PublicHeader() {
  const pathname = usePathname();
  const [mobileOpen, setMobileOpen] = useState(false);
  const [headerHidden, setHeaderHidden] = useState(false);
  const [headerScrolled, setHeaderScrolled] = useState(false);
  const scrollAnchor = useRef(0);
  const opportunityActive = OPPORTUNITY_LINKS.some((item) => pathname === item.href || pathname.startsWith(`${item.href}/`));
  const productActive = PRODUCT_LINKS.some((item) => !item.external && pathname === item.href);
  const companyActive = COMPANY_LINKS.some((item) => pathname === item.href || pathname.startsWith(`${item.href}/`));

  // Close the mobile panel on navigation.
  useEffect(() => {
    setMobileOpen(false);
  }, [pathname]);

  // Scroll-lock while the mobile panel is open.
  useEffect(() => {
    document.body.style.overflow = mobileOpen ? "hidden" : "";
    return () => {
      document.body.style.overflow = "";
    };
  }, [mobileOpen]);

  useEffect(() => {
    let frame: number | null = null;
    scrollAnchor.current = Math.max(window.scrollY, 0);

    const updateHeader = () => {
      frame = null;
      const currentY = Math.max(window.scrollY, 0);
      setHeaderScrolled(currentY > 20);

      if (mobileOpen || currentY < 96) {
        setHeaderHidden(false);
        scrollAnchor.current = currentY;
        return;
      }

      const movement = currentY - scrollAnchor.current;
      if (movement > 12) {
        setHeaderHidden(true);
        scrollAnchor.current = currentY;
      } else if (movement < -8) {
        setHeaderHidden(false);
        scrollAnchor.current = currentY;
      }
    };

    const onScroll = () => {
      if (frame === null) frame = window.requestAnimationFrame(updateHeader);
    };

    window.addEventListener("scroll", onScroll, { passive: true });
    updateHeader();
    return () => {
      window.removeEventListener("scroll", onScroll);
      if (frame !== null) window.cancelAnimationFrame(frame);
    };
  }, [mobileOpen, pathname]);

  // Esc closes desktop dropdowns (blur) and the mobile panel.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key !== "Escape") return;
      setMobileOpen(false);
      (document.activeElement as HTMLElement | null)?.blur?.();
    };
    document.addEventListener("keydown", onKey);
    return () => document.removeEventListener("keydown", onKey);
  }, []);

  return (
    <header className={`header${headerHidden ? " header-hidden" : ""}${headerScrolled ? " header-scrolled" : ""}${mobileOpen ? " header-menu-open" : ""}`}>
      <div className="header-inner">
        <Link href="/" className="public-brand" aria-label="Nexora home">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/nav-logo.png" alt="" />
          <strong>Nexora</strong>
        </Link>

        <nav className="nav-links" aria-label="Main">
          <DropGroup label="Opportunities" links={OPPORTUNITY_LINKS} active={opportunityActive} />
          <Link className={pathname === "/how-it-works" ? "active" : ""} href="/how-it-works">How it works</Link>
          <DropGroup label="Products" links={PRODUCT_LINKS} active={productActive} />
          <DropGroup label="Company" links={COMPANY_LINKS} active={companyActive} />
        </nav>

        <div className="nav-auth">
          <Link href="/login" className="btn btn-login">
            Sign in
          </Link>
          <Link href="/register" className="btn btn-signup">
            Create free account <span aria-hidden="true">→</span>
          </Link>
          <button
            className="nav-burger"
            aria-label={mobileOpen ? "Close menu" : "Open menu"}
            aria-expanded={mobileOpen}
            onClick={() => setMobileOpen((v) => !v)}
          >
            {mobileOpen ? (
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                <path d="M18 6L6 18M6 6l12 12" />
              </svg>
            ) : (
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                <path d="M3 6h18M3 12h18M3 18h18" />
              </svg>
            )}
          </button>
        </div>
      </div>

      {mobileOpen && (
        <div className="nav-mobile" role="dialog" aria-label="Menu">
          <div className="nav-mobile-group">
            <div className="nav-mobile-head">Opportunities</div>
            {OPPORTUNITY_LINKS.map((l) => (
              <Link href={l.href} key={l.href}>
                {l.label}
              </Link>
            ))}
          </div>
          <div className="nav-mobile-group">
            <div className="nav-mobile-head">Learn</div>
            <Link href="/how-it-works">How it works</Link>
          </div>
          <div className="nav-mobile-group">
            <div className="nav-mobile-head">Products</div>
            {PRODUCT_LINKS.map((item) => <NavItemLink item={item} key={item.href} />)}
          </div>
          <div className="nav-mobile-group">
            <div className="nav-mobile-head">Company</div>
            {COMPANY_LINKS.map((l) => (
              <Link href={l.href} key={l.href}>
                {l.label}
              </Link>
            ))}
          </div>
          <div className="nav-mobile-auth">
            <Link href="/login" className="btn btn-login">
              Sign in
            </Link>
            <Link href="/register" className="btn btn-signup">
              Create free account
            </Link>
          </div>
        </div>
      )}
    </header>
  );
}
