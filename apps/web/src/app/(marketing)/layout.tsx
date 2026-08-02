import type { ReactNode } from "react";
// Route-scoped CSS: importing here loads these stylesheets only for marketing
// routes, reproducing the original per-page <link> isolation.
import "@/styles/nexora-public.css";
import "@/styles/public-interactive.css";
import "@/styles/content-page.css";
import "@/styles/public-sections.css";
import { PublicHeader } from "@/components/public/PublicHeader";
import { PublicFooter } from "@/components/public/PublicFooter";
import { Reveal } from "@/components/public/Reveal";
import { PublicInteractive } from "@/components/public/PublicInteractive";

export default function MarketingLayout({ children }: { children: ReactNode }) {
  return (
    <>
      <PublicHeader />
      {children}
      <PublicFooter />
      <Reveal />
      <PublicInteractive />
    </>
  );
}
