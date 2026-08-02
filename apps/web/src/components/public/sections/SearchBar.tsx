"use client";

// Hero search with live type-ahead (logic extracted from HeroSection) plus a
// rotating placeholder. Hydration-safe: SSR renders placeholders[0]; rotation
// starts in useEffect and is disabled under reduced motion or while typing.
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { useOpportunities } from "@/lib/hooks/useOpportunities";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";

const DEFAULT_PLACEHOLDERS = [
  "Try 'AI hackathon'…",
  "Try 'remote internship'…",
  "Try 'data science competition'…",
  "What do you want to build or join?",
];

type SearchBarProps = {
  placeholders?: string[];
  buttonLabel?: string;
};

export function SearchBar({
  placeholders = DEFAULT_PLACEHOLDERS,
  buttonLabel = "Search opportunities",
}: SearchBarProps) {
  const router = useRouter();
  const reduced = useReducedMotion();
  const { data: opportunities = [] } = useOpportunities();
  const [term, setTerm] = useState("");
  const [open, setOpen] = useState(false);
  const [phIndex, setPhIndex] = useState(0);
  const wrapRef = useRef<HTMLDivElement>(null);

  const go = (q: string) => {
    router.push(q ? `/opportunities?search=${encodeURIComponent(q)}` : "/opportunities");
  };

  const matches =
    term.trim().length > 0
      ? opportunities
          .filter((item) => {
            const hay = `${item.title || ""} ${item.tag || item.category || ""} ${item.focus || ""}`.toLowerCase();
            return hay.includes(term.trim().toLowerCase());
          })
          .slice(0, 5)
      : [];

  useEffect(() => {
    const onDocClick = (e: MouseEvent) => {
      if (wrapRef.current && !wrapRef.current.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener("click", onDocClick);
    return () => document.removeEventListener("click", onDocClick);
  }, []);

  useEffect(() => {
    if (reduced || term || placeholders.length < 2) return;
    const id = window.setInterval(() => {
      setPhIndex((i) => (i + 1) % placeholders.length);
    }, 2600);
    return () => window.clearInterval(id);
  }, [reduced, term, placeholders.length]);

  return (
    <div className="search-container search-typeahead" ref={wrapRef}>
      <input
        type="text"
        className="search-input"
        placeholder={placeholders[phIndex]}
        aria-label="Search opportunities"
        value={term}
        onChange={(e) => {
          setTerm(e.target.value);
          setOpen(true);
        }}
        onKeyDown={(e) => {
          if (e.key === "Enter") {
            e.preventDefault();
            go(term);
          }
        }}
      />
      <button className="btn btn-signup nx-search-btn" onClick={() => go(term)}>
        {buttonLabel}
      </button>

      {open && term.trim() && (
        <div className="search-results open">
          {matches.length === 0 ? (
            <>
              <div className="search-result-empty">No matches yet — try a broader keyword.</div>
              <div className="search-result-cta" onClick={() => go(term)}>
                Browse all opportunities →
              </div>
            </>
          ) : (
            <>
              {matches.map((item) => (
                <div className="search-result" key={item.id} onClick={() => go(term)}>
                  <span className="search-result-title">{item.title || "Untitled"}</span>
                  <span className="search-result-tag">
                    {item.tag || item.category || "Opportunity"}
                  </span>
                </div>
              ))}
              <div className="search-result-cta" onClick={() => go(term)}>
                See all results →
              </div>
            </>
          )}
        </div>
      )}
    </div>
  );
}
