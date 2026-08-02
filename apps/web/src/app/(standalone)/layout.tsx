import type { ReactNode } from "react";
import "@/styles/verify-email.css";
import { BodyClass } from "@/components/BodyClass";

export default function StandaloneLayout({ children }: { children: ReactNode }) {
  return (
    <>
      <BodyClass name="verify-page" />
      {children}
    </>
  );
}
