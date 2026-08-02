"use client";

// Rotating category word for the hero headline. Hydration-safe: SSR renders
// words[0] and the interval only starts in useEffect. Zero layout shift: all
// words are grid-stacked in one cell so the slot reserves the widest word.
// SEO/a11y: the full static phrase lives in a visually-hidden span; the
// animated stack is aria-hidden.
import { useEffect, useState } from "react";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";

type RotatingWordProps = {
  words: string[];
  intervalMs?: number;
};

export function RotatingWord({ words, intervalMs = 2200 }: RotatingWordProps) {
  const [index, setIndex] = useState(0);
  const reduced = useReducedMotion();

  useEffect(() => {
    if (reduced || words.length < 2) return;
    const id = window.setInterval(() => {
      setIndex((i) => (i + 1) % words.length);
    }, intervalMs);
    return () => window.clearInterval(id);
  }, [reduced, words.length, intervalMs]);

  return (
    <>
      <span className="sr-only">{words.join(", ")}</span>
      <span className="nx-rotator" aria-hidden="true">
        {words.map((word, i) => (
          <span key={word} className={`nx-rotator-word${i === index ? " is-active" : ""}`}>
            {word}
          </span>
        ))}
      </span>
    </>
  );
}
