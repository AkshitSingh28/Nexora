"use client";

// Applies a class to <body> for the lifetime of the route. Lets us preserve the
// original page-level body classes (e.g. body.auth-page) without editing the
// ported CSS, since <body> lives in the root layout.
import { useEffect } from "react";

export function BodyClass({ name }: { name: string }) {
  useEffect(() => {
    document.body.classList.add(name);
    return () => document.body.classList.remove(name);
  }, [name]);
  return null;
}
