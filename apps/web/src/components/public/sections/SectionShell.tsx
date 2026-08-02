// Standard section wrapper: kicker + heading + optional sub, then children.
// Replaces the ad-hoc inline section headers scattered across marketing pages.
import type { ReactNode } from "react";

type SectionShellProps = {
  kicker?: string;
  heading: string;
  sub?: string;
  align?: "center" | "left";
  children?: ReactNode;
  className?: string;
};

export function SectionShell({
  kicker,
  heading,
  sub,
  align = "center",
  children,
  className,
}: SectionShellProps) {
  return (
    <section className={`nx-section container${className ? ` ${className}` : ""}`}>
      <div className={`nx-section-head nx-section-head--${align} reveal`}>
        {kicker ? <div className="nx-kicker">{kicker}</div> : null}
        <h2 className="nx-heading">{heading}</h2>
        {sub ? <p className="nx-sub">{sub}</p> : null}
      </div>
      {children}
    </section>
  );
}
