import type { Metadata, Viewport } from "next";
import { AuthProvider } from "@/components/auth-provider";
import "./globals.css";
import "./teams-public.css";

export const metadata: Metadata = {
  metadataBase: new URL("https://organisers.tonexora.com"),
  title: {
    default: "Nexora Organisers — Run opportunities end to end",
    template: "%s · Nexora Organisers"
  },
  description:
    "The operating portal for organisations that run student competitions, hackathons, fellowships and campus programs.",
  manifest: "/manifest.webmanifest",
  icons: {
    icon: "/icon-192.png",
    apple: "/icon-192.png"
  },
  openGraph: {
    title: "Nexora Organisers",
    description: "From announcement to outcomes, run the entire student opportunity in one portal.",
    url: "https://organisers.tonexora.com",
    siteName: "Nexora Organisers",
    images: [{ url: "/og.png", width: 1200, height: 630 }],
    type: "website"
  }
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#08080b"
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body><AuthProvider>{children}</AuthProvider></body>
    </html>
  );
}
