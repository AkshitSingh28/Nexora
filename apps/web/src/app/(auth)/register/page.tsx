import { Suspense } from "react";
import Link from "next/link";
import { AuthForm } from "@/components/auth/AuthForm";

// Ported from register.html.
export default function RegisterPage() {
  return (
    <>
      <div className="auth-left">
        <nav className="auth-nav">
          <Link
            href="/"
            className="brand"
            style={{ display: "inline-flex", alignItems: "center", gap: 12, fontWeight: 700, letterSpacing: "0.1em", color: "#fff", textDecoration: "none" }}
          >
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img
              src="/assets/nav-logo.png"
              alt="Nexora Logo"
              style={{ width: 32, height: 32, objectFit: "contain", mixBlendMode: "screen" }}
            />
            NEXORA
          </Link>
        </nav>
        <Suspense fallback={null}>
          <AuthForm mode="register" />
        </Suspense>
      </div>

      <div className="auth-right">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/assets/nexora-logo-mark-white.svg" alt="Nexora Logo" className="auth-logo-bg" />
      </div>
    </>
  );
}
