"use client";

// Scroll-linked step spine (Discover / Track / Grow). Each step pairs copy with
// a real product slice. Activation is scroll-position-driven via
// IntersectionObserver (same pattern as Reveal); reduced motion or no-IO
// environments render every step active.
import { useEffect, useRef, useState, type ReactNode } from "react";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";

export type SpineStep = {
  id: string;
  kicker?: string;
  title: string;
  body: string;
  visual: ReactNode;
};

export function StepSpine({ steps }: { steps: SpineStep[] }) {
  const reduced = useReducedMotion();
  const [active, setActive] = useState(0);
  const [allActive, setAllActive] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (reduced || !("IntersectionObserver" in window)) {
      setAllActive(true);
      return;
    }
    const root = rootRef.current;
    if (!root) return;
    const items = Array.from(root.querySelectorAll<HTMLElement>("[data-spine-step]"));
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            const idx = Number((entry.target as HTMLElement).dataset.spineStep);
            if (!Number.isNaN(idx)) setActive(idx);
          }
        });
      },
      { threshold: 0.5 },
    );
    items.forEach((el) => io.observe(el));
    return () => io.disconnect();
  }, [reduced, steps.length]);

  return (
    <div className="nx-spine" ref={rootRef}>
      {steps.map((step, i) => {
        const isActive = allActive || i === active;
        const isDone = !allActive && i < active;
        return (
          <div
            className={`nx-spine-step${isActive ? " is-active" : ""}${isDone ? " is-done" : ""}`}
            data-spine-step={i}
            key={step.id}
          >
            <div className="nx-spine-rail" aria-hidden="true">
              <span className="nx-spine-node">{i + 1}</span>
              {i < steps.length - 1 ? <span className="nx-spine-line" /> : null}
            </div>
            <div className="nx-spine-content">
              {step.kicker ? <div className="nx-kicker">{step.kicker}</div> : null}
              <h3 className="nx-spine-title">{step.title}</h3>
              <p className="nx-spine-body">{step.body}</p>
              <div className="nx-spine-visual">{step.visual}</div>
            </div>
          </div>
        );
      })}
    </div>
  );
}
