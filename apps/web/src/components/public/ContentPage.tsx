import type { ReactNode } from "react";
import { SourceMarquee } from "@/components/public/sections/SourceMarquee";

// Long-form content page wrapper (content-wrapper / content-title / content-body).
export function ContentPage({
  title,
  children,
  reveal = true,
  showSources = true,
}: {
  title: string;
  children: ReactNode;
  reveal?: boolean;
  showSources?: boolean;
}) {
  return (
    <>
      <main>
        <section className={`container section${reveal ? " reveal" : ""}`}>
          <div className="content-wrapper">
            <h1 className="content-title">{title}</h1>
            <div className="content-body">{children}</div>
          </div>
        </section>
      </main>
      {showSources && (
        <section className="container" style={{ paddingBottom: "var(--section-y)" }}>
          <SourceMarquee />
        </section>
      )}
    </>
  );
}
