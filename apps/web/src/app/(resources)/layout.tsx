import type { ReactNode } from "react";
// Resources/SEO pages use the nx-* class family in nexora-public.css and the
// body.nx-public-body theme.
import "@/styles/nexora-public.css";
import { BodyClass } from "@/components/BodyClass";

export default function ResourcesLayout({ children }: { children: ReactNode }) {
  return (
    <>
      <BodyClass name="nx-public-body" />
      {children}
    </>
  );
}
