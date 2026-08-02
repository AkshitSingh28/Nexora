"use client";

// Shared count-up hook (extracted from the duplicated copies in HeroSection and
// LiveStats). Renders `initial` (the SSR-provided number) immediately so real
// numbers are in first paint, then eases to the live client value only if it
// differs. Respects prefers-reduced-motion by snapping to the final value.
import { useEffect, useState } from "react";
import { prefersReducedMotion } from "./useReducedMotion";

const fmt = (n: number) => Math.round(n).toLocaleString() + "+";

export function useCountUp(target: number, opts: { initial?: number } = {}): string {
  const { initial = 0 } = opts;
  const [display, setDisplay] = useState(initial > 0 ? fmt(initial) : "");

  useEffect(() => {
    if (!target) return;
    if (
      prefersReducedMotion() ||
      document.hidden ||
      typeof window.requestAnimationFrame !== "function"
    ) {
      setDisplay(fmt(target));
      return;
    }
    const from = initial > 0 && initial < target ? initial : 0;
    const duration = 1100;
    const start = performance.now();
    let raf = 0;
    const tick = (now: number) => {
      const p = Math.min((now - start) / duration, 1);
      const eased = 1 - Math.pow(1 - p, 3);
      setDisplay(fmt(from + (target - from) * eased));
      if (p < 1) raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    const safety = window.setTimeout(() => setDisplay(fmt(target)), duration + 250);
    return () => {
      cancelAnimationFrame(raf);
      window.clearTimeout(safety);
    };
  }, [target, initial]);

  return display;
}
