import type { Metadata } from "next";
import { AuthProvider } from "@/components/auth-provider";
import "./globals.css";

export const metadata: Metadata = {
  title: "Nexora Teams",
  description: "The complete operating portal for student teams.",
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? "https://teams.tonexora.com"),
  manifest: "/manifest.webmanifest",
  icons: { icon: "/nexora-logo.png" },
  openGraph: {
    title: "Nexora Teams — One team. One source of truth.",
    description: "Plan, build, report and showcase your student project from one team workspace.",
    type: "website",
    images: [{ url: "/og.png", width: 1536, height: 1024, alt: "Nexora Teams workspace" }]
  },
  twitter: {
    card: "summary_large_image",
    title: "Nexora Teams — One team. One source of truth.",
    description: "Plan, build, report and showcase your student project from one team workspace.",
    images: ["/og.png"]
  }
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body><AuthProvider>{children}</AuthProvider></body>
    </html>
  );
}
