import type { ReactNode } from "react";
import "@/styles/nexora-public.css";
import { BodyClass } from "@/components/BodyClass";

// Auth pages (login/register/verify) carry their own split-screen chrome, so no
// shared header/footer here. They used body.auth-page in the original.
export default function AuthLayout({ children }: { children: ReactNode }) {
  return (
    <>
      <BodyClass name="auth-page" />
      {children}
    </>
  );
}
