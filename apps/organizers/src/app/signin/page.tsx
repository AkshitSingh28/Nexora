import type { Metadata } from "next";
import { SigninCard } from "@/components/signin-card";

export const metadata: Metadata = { title: "Sign in" };

export default async function SigninPage({ searchParams }: { searchParams: Promise<{ mode?: string; next?: string }> }) {
  const query = await searchParams;
  const nextPath = query.next?.startsWith("/") && !query.next.startsWith("//") ? query.next : "/dashboard";
  return <SigninCard initialMode={query.mode === "signup" ? "signup" : "signin"} nextPath={nextPath} />;
}
