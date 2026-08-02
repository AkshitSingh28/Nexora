"use client";

/**
 * GmailTrackerDemo — the interactive centrepiece of the Gmail-tracker page.
 *
 * It's a *mock*: a fake inbox streams three canned emails, and for each one the
 * demo mimics exactly what the real Cloud Function does — read the subject,
 * match a keyword, and advance one application card along the tracker pipeline.
 * The keyword rules below are copied verbatim from `statusFromEmailSignal()` in
 * link_app/functions/index.js so the demo can't drift from the real product.
 *
 * Nothing here talks to Gmail or Firebase — it's pure presentation. The real
 * scanner is server-side, opt-in and read-only; this only visualises the result.
 *
 * Motion contract: self-runs while on-screen, pauses when scrolled away, and
 * renders a static final frame when the user prefers reduced motion. The dots
 * and Replay button make it steppable by hand too.
 */

import { useCallback, useEffect, useRef, useState } from "react";
import { TRACK_STAGES } from "@/lib/dashboard/tracker";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";
// Styles travel with the component so it renders correctly on any page that
// uses it (home + /gmail-tracker). Next dedupes the import across routes.
import "@/styles/gmail-tracker.css";

// One scripted email → the stage the real classifier would assign it.
type MailEvent = {
  from: string;
  initial: string; // avatar letter
  subject: string;
  // `keyword` is the exact substring we highlight; it's why the mail matched.
  keyword: string;
  stage: (typeof TRACK_STAGES)[number];
  note: string; // the notification the user would receive
};

const TIMELINE: MailEvent[] = [
  {
    from: "Devpost",
    initial: "D",
    subject: "Your submission to HackMIT has been received",
    keyword: "received",
    stage: "Applied",
    note: "Moved “HackMIT ’26” to Applied",
  },
  {
    from: "Google STEP",
    initial: "G",
    subject: "Next steps: your coding assessment invitation",
    keyword: "assessment",
    stage: "Interview",
    note: "Moved “HackMIT ’26” to Interview",
  },
  {
    from: "MLH Fellowship",
    initial: "M",
    subject: "Congratulations — you’ve been selected 🎉",
    keyword: "selected",
    stage: "Offer",
    note: "Moved “HackMIT ’26” to Offer",
  },
];

// Only the stages this story actually touches get lit along the way; the rest
// stay in the rail so the pipeline reads as the real seven-stage taxonomy.
const STORY_STAGES = new Set<string>(["Saved", ...TIMELINE.map((e) => e.stage)]);

const STEP_MS = 3200; // dwell per email
const SCAN_MS = 1000; // "reading the email" beat before the pipeline advances

// Split a subject around its matched keyword so we can wrap the match in a mark.
function highlight(subject: string, keyword: string) {
  const i = subject.toLowerCase().indexOf(keyword.toLowerCase());
  if (i === -1) return [subject, "", ""] as const;
  return [
    subject.slice(0, i),
    subject.slice(i, i + keyword.length),
    subject.slice(i + keyword.length),
  ] as const;
}

export function GmailTrackerDemo() {
  const reduced = useReducedMotion();
  const rootRef = useRef<HTMLDivElement>(null);

  // `idx` = which email is on screen. `scanned` = whether we've finished
  // "reading" it and advanced the pipeline (drives the two-beat animation).
  const [idx, setIdx] = useState(0);
  const [scanned, setScanned] = useState(false);
  const [running, setRunning] = useState(false); // true only while in view

  const mail = TIMELINE[idx];
  // The lit stage: the current email's stage once scanned, otherwise the
  // previous email's stage (so the card holds position mid-scan).
  const activeStage = scanned
    ? mail.stage
    : idx === 0
      ? "Saved"
      : TIMELINE[idx - 1].stage;
  const activeStageIdx = TRACK_STAGES.indexOf(activeStage as (typeof TRACK_STAGES)[number]);

  // Jump to a specific email (used by the dots and to reset on replay).
  const goTo = useCallback((next: number) => {
    setIdx(next);
    setScanned(false);
  }, []);

  // Reduced motion / no-JS-friendly fallback: freeze on the final, fully-scanned
  // frame so the story's outcome is still legible without any animation.
  useEffect(() => {
    if (reduced) {
      setIdx(TIMELINE.length - 1);
      setScanned(true);
    }
  }, [reduced]);

  // Pause the loop unless the demo is actually visible — mirrors ProfileStrength.
  useEffect(() => {
    if (reduced) return;
    const el = rootRef.current;
    if (!el || !("IntersectionObserver" in window)) {
      setRunning(true);
      return;
    }
    const io = new IntersectionObserver(
      (entries) => setRunning(entries.some((e) => e.isIntersecting)),
      { threshold: 0.35 },
    );
    io.observe(el);
    return () => io.disconnect();
  }, [reduced]);

  // Two-beat cadence: reveal email → (SCAN_MS) → mark scanned → (STEP_MS) → next.
  useEffect(() => {
    if (reduced || !running) return;
    const scanTimer = setTimeout(() => setScanned(true), SCAN_MS);
    const stepTimer = setTimeout(() => {
      setScanned(false);
      setIdx((i) => (i + 1) % TIMELINE.length);
    }, STEP_MS);
    return () => {
      clearTimeout(scanTimer);
      clearTimeout(stepTimer);
    };
  }, [idx, running, reduced]);

  const [pre, mark, post] = highlight(mail.subject, mail.keyword);

  return (
    <div className="gt-demo reveal" ref={rootRef}>
      {/* LEFT — the mock inbox: one email, its keyword highlighted mid-scan. */}
      <div className="gt-inbox">
        <div className="gt-inbox-bar">
          <span className="gt-dot gt-dot--red" />
          <span className="gt-dot gt-dot--amber" />
          <span className="gt-dot gt-dot--green" />
          <span className="gt-inbox-title">Inbox — read-only</span>
          <span className="gt-lock" title="Nexora only reads subject lines">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <rect x="3" y="11" width="18" height="11" rx="2" />
              <path d="M7 11V7a5 5 0 0 1 10 0v4" />
            </svg>
            Read-only
          </span>
        </div>

        <div className={`gt-mail${scanned ? " is-scanned" : ""}`} key={idx}>
          <div className="gt-avatar">{mail.initial}</div>
          <div className="gt-mail-body">
            <div className="gt-mail-from">
              <span>{mail.from}</span>
              <span className="gt-mail-meta">now</span>
            </div>
            <div className="gt-mail-subject">
              {pre}
              <mark className="gt-key">{mark}</mark>
              {post}
            </div>
            {/* The scan line sweeps across while we're "reading" the subject. */}
            {!reduced && <span className="gt-scanline" aria-hidden="true" />}
          </div>
        </div>

        <div className="gt-status" aria-live="polite">
          {scanned ? (
            <span className="gt-status-done">
              Matched “{mail.keyword}” → <strong>{mail.stage}</strong>
            </span>
          ) : (
            <span className="gt-status-scan">Reading subject line…</span>
          )}
        </div>
      </div>

      {/* RIGHT — the one application card, moving down the real pipeline. */}
      <div className="gt-track">
        <div className="gt-card">
          <div className="gt-card-top">
            <div className="gt-card-title">HackMIT ’26</div>
            <span className={`gt-badge gt-badge--${activeStage.toLowerCase()}`}>{activeStage}</span>
          </div>
          <div className="gt-card-sub">Hackathon · Auto-tracked from Gmail</div>
        </div>

        <ol className="gt-pipeline" aria-label="Application pipeline">
          {TRACK_STAGES.map((stage, i) => {
            const isActive = stage === activeStage;
            const isDone = i < activeStageIdx && STORY_STAGES.has(stage);
            const inStory = STORY_STAGES.has(stage);
            return (
              <li
                key={stage}
                className={
                  "gt-stage" +
                  (isActive ? " is-active" : "") +
                  (isDone ? " is-done" : "") +
                  (inStory ? "" : " is-muted")
                }
              >
                <span className="gt-stage-node" />
                <span className="gt-stage-label">{stage}</span>
                {isActive && scanned && <span className="gt-pulse" aria-hidden="true" />}
              </li>
            );
          })}
        </ol>

        {/* The notification toast the user would actually get — appears on match. */}
        <div className={`gt-toast${scanned ? " is-show" : ""}`} aria-live="polite">
          <span className="gt-toast-icon" aria-hidden="true">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9M13.7 21a2 2 0 0 1-3.4 0" />
            </svg>
          </span>
          {mail.note}
        </div>
      </div>

      {/* Controls — dots to scrub between emails, Replay to restart the loop. */}
      <div className="gt-controls">
        <div className="gt-dots" role="tablist" aria-label="Demo steps">
          {TIMELINE.map((e, i) => (
            <button
              key={e.from}
              type="button"
              className={`gt-dot-btn${i === idx ? " is-active" : ""}`}
              aria-label={`Show ${e.from} email`}
              aria-selected={i === idx}
              role="tab"
              onClick={() => goTo(i)}
            />
          ))}
        </div>
        <button type="button" className="gt-replay" onClick={() => goTo(0)}>
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
            <path d="M23 4v6h-6M1 20v-6h6" />
            <path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15" />
          </svg>
          Replay
        </button>
      </div>
    </div>
  );
}
