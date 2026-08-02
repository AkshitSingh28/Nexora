"use client";

// Shared prefers-reduced-motion hook. SSR-safe: returns false on the server and
// during the first client render (before hydration effects run), then tracks the
// media query live. Every JS-driven animation on the public site (count-ups,
// rotating words, kanban autoplay, scroll-linked steps) must consume this and
// render its final/static state when it returns true.
import { useEffect, useState } from "react";

const QUERY = "(prefers-reduced-motion: reduce)";

export function useReducedMotion(): boolean {
  const [reduced, setReduced] = useState(false);

  useEffect(() => {
    const mql = window.matchMedia(QUERY);
    setReduced(mql.matches);
    const onChange = (e: MediaQueryListEvent) => setReduced(e.matches);
    mql.addEventListener("change", onChange);
    return () => mql.removeEventListener("change", onChange);
  }, []);

  return reduced;
}

// Non-hook variant for imperative code paths (e.g. inside event handlers or
// setup functions that run outside the React render cycle).
export function prefersReducedMotion(): boolean {
  if (typeof window === "undefined" || !window.matchMedia) return false;
  return window.matchMedia(QUERY).matches;
}
