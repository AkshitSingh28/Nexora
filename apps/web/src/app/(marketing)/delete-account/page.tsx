"use client";

import { useRouter } from "next/navigation";

// Ported from delete-account.html.
export default function DeleteAccountPage() {
  const router = useRouter();
  return (
    <>
      <main>
        <section className="container section" style={{ display: "flex", justifyContent: "center", minHeight: "70vh", alignItems: "center" }}>
          <div style={{ background: "var(--bg-card)", padding: 48, borderRadius: "var(--radius-lg)", border: "1px solid var(--border-light)", width: "100%", maxWidth: 480, textAlign: "center" }}>
            <h2 style={{ fontSize: 32, marginBottom: 8 }}>Delete Account</h2>
            <p style={{ color: "var(--text-muted)", marginBottom: 32 }}>Access your builder profile</p>

            <input
              type="email"
              placeholder="Email Address"
              style={{ width: "100%", height: 48, background: "var(--bg-main)", border: "1px solid var(--border-strong)", borderRadius: "var(--radius-btn)", padding: "0 16px", color: "#fff", marginBottom: 16, fontFamily: "inherit" }}
            />
            <input
              type="password"
              placeholder="Password"
              style={{ width: "100%", height: 48, background: "var(--bg-main)", border: "1px solid var(--border-strong)", borderRadius: "var(--radius-btn)", padding: "0 16px", color: "#fff", marginBottom: 24, fontFamily: "inherit" }}
            />

            <button className="btn btn-signup" style={{ width: "100%", height: 48 }} onClick={() => router.push("/")}>
              Continue
            </button>
          </div>
        </section>
      </main>
    </>
  );
}
