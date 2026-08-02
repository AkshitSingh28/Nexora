import type { ReactNode } from "react";
import { Inter } from "next/font/google";
// public-projects.html used the main-style.css design (distinct from the rest of
// the marketing site), Inter font, and its own header/footer.
import "@/styles/main-style.css";
import "@/styles/public-projects.css";
import { Reveal } from "@/components/public/Reveal";
import { PublicInteractive } from "@/components/public/PublicInteractive";

const inter = Inter({ subsets: ["latin"], weight: ["400", "500", "600", "700", "800"] });

export default function MainStyleLayout({ children }: { children: ReactNode }) {
  return (
    <div className={inter.className}>
      {children}
      <Reveal />
      <PublicInteractive />
    </div>
  );
}
