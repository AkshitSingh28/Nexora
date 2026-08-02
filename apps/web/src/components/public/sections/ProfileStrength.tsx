"use client";

// Illustrative profile-strength slice for the "Grow" step. Clearly labeled as an
// example — this is the one marketing visual that is not live data, so it says so.
import { useEffect, useRef, useState } from "react";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";

export function ProfileStrength({ percent = 82 }: { percent?: number }) {
  const reduced = useReducedMotion();
  const [filled, setFilled] = useState(false);
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (reduced) {
      setFilled(true);
      return;
    }
    const el = ref.current;
    if (!el || !("IntersectionObserver" in window)) {
      setFilled(true);
      return;
    }
    const io = new IntersectionObserver(
      (entries) => {
        if (entries.some((e) => e.isIntersecting)) {
          setFilled(true);
          io.disconnect();
        }
      },
      { threshold: 0.4 },
    );
    io.observe(el);
    return () => io.disconnect();
  }, [reduced]);

  return (
    <div className="nx-profile-strength" ref={ref}>
      <div className="nx-profile-strength-head">
        <span className="nx-profile-strength-label">Profile strength</span>
        <span className="nx-profile-strength-value">{percent}%</span>
      </div>
      <div className="nx-profile-strength-bar">
        <div
          className="nx-profile-strength-fill"
          style={{ width: filled ? `${percent}%` : "0%" }}
        />
      </div>
      <div className="nx-profile-strength-note">Example profile</div>
    </div>
  );
}
