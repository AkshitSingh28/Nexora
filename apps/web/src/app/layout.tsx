import type { Metadata } from "next";
import type { ReactNode } from "react";
import { Plus_Jakarta_Sans } from "next/font/google";
import { Providers } from "@/components/providers";

// Single app-wide font load (replaces the render-blocking CSS @imports that
// nexora-public.css and dashboard.css used to carry).
const jakarta = Plus_Jakarta_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700", "800"],
  display: "swap",
  variable: "--font-jakarta",
});

export const metadata: Metadata = {
  metadataBase: new URL("https://tonexora.com"),
  title: "Nexora | Find your next big win.",
  description:
    "Nexora helps student builders discover career paths, organize applications, and turn projects into visible proof of work.",
  openGraph: {
    type: "website",
    url: "https://tonexora.com/",
    siteName: "Nexora",
    title: "Nexora | Student Opportunities, Internships and Hackathons",
    description:
      "Discover opportunities, track applications, and build proof of your work with Nexora.",
    images: [
      {
        url: "/nexora-social-preview.png",
        width: 1200,
        height: 630,
        alt: "Nexora — discover opportunities, track applications, and build proof of work",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "Nexora | Find your next big win.",
    description:
      "Discover opportunities, track applications, and build proof of your work with Nexora.",
    images: ["/nexora-social-preview.png"],
  },
  icons: {
    icon: "/favicon.svg",
    apple: "/apple-touch-icon.png",
  },
};

// Root layout intentionally ships no page CSS — each route group imports its own
// stylesheet so the App Router route-scopes them, reproducing the per-page CSS
// isolation the original multi-page site relied on.
export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en" className={jakarta.variable}>
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
