import { Suspense } from "react";
import Link from "next/link";
import { WorkspaceChoice } from "@/components/auth/WorkspaceChoice";

export default function ChooseWorkspacePage() {
  return <>
    <div className="auth-left">
      <nav className="auth-nav"><Link href="/" className="brand" style={{ display: "inline-flex", alignItems: "center", gap: 12, fontWeight: 700, letterSpacing: ".1em", color: "#fff", textDecoration: "none" }}><img src="/assets/nav-logo.png" alt="Nexora Logo" style={{ width: 32, height: 32, objectFit: "contain", mixBlendMode: "screen" }}/>NEXORA</Link></nav>
      <Suspense fallback={null}><WorkspaceChoice/></Suspense>
    </div>
    <div className="auth-right"><img src="/assets/nexora-logo-mark-white.svg" alt="" className="auth-logo-bg"/></div>
  </>;
}
