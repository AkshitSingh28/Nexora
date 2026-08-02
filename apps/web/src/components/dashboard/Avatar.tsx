"use client";

// Robust avatar: prefers the user's real photoURL, falls back to ui-avatars, and
// if the image fails to load shows the user's initials so the chrome never renders
// a broken image (ui-avatars.com is external and has been known to hang/timeout).
import { useState } from "react";

export function avatarUrl(photoURL: string | null | undefined, name: string): string {
  if (photoURL) return photoURL;
  return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=0f172a&color=fff&size=150`;
}

export function initials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean).slice(0, 2);
  return parts.map((w) => w[0]?.toUpperCase() ?? "").join("") || "?";
}

export function Avatar({
  src,
  name,
  className,
}: {
  src?: string | null;
  name: string;
  className?: string;
}) {
  const [failed, setFailed] = useState(false);
  const showImg = Boolean(src) && !failed;
  return (
    <span className={`av ${className ?? ""}`} data-initials={initials(name)} aria-hidden="true">
      {showImg && (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={src ?? undefined} alt={name} onError={() => setFailed(true)} />
      )}
    </span>
  );
}
