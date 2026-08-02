"use client";

// Scroll-reveal behavior ported from reveal.js. Mounted once in the marketing
// layout; it observes any .reveal elements on the current page and adds .in.
// Hardened so content is never left permanently invisible.
import { useEffect } from "react";
import { usePathname } from "next/navigation";

export function Reveal() {
  const pathname = usePathname();

  useEffect(() => {
    const els = Array.prototype.slice.call(
      document.querySelectorAll(".reveal"),
    ) as HTMLElement[];
    if (!els.length) return;

    const reveal = (el: HTMLElement) => el.classList.add("in");
    const revealAll = () => els.forEach(reveal);

    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce || !("IntersectionObserver" in window)) {
      revealAll();
      return;
    }

    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            reveal(entry.target as HTMLElement);
            io.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.05, rootMargin: "0px 0px -5% 0px" },
    );

    els.forEach((el, i) => {
      el.style.transitionDelay = `${Math.min(i % 6, 5) * 60}ms`;
      io.observe(el);
    });

    const checkInView = () => {
      const h = window.innerHeight || document.documentElement.clientHeight;
      els.forEach((el) => {
        if (el.classList.contains("in")) return;
        const r = el.getBoundingClientRect();
        if (r.top < h * 0.95 && r.bottom > 0) reveal(el);
      });
    };
    window.addEventListener("scroll", checkInView, { passive: true });
    window.addEventListener("resize", checkInView);
    checkInView();

    const safety = window.setTimeout(revealAll, 2200);
    return () => {
      io.disconnect();
      window.removeEventListener("scroll", checkInView);
      window.removeEventListener("resize", checkInView);
      window.clearTimeout(safety);
    };
  }, [pathname]);

  return null;
}
