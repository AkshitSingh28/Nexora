const INTERNAL_ORIGIN = "https://teams.tonexora.com";
const DEFAULT_SIGN_IN_DESTINATION = "/dashboard";

/**
 * Keeps post-authentication navigation on Nexora Teams. Browsers treat
 * backslashes as URL separators, so prefix checks alone are not sufficient.
 */
export function safeInternalPath(
  candidate: string | null | undefined,
  fallback = DEFAULT_SIGN_IN_DESTINATION
) {
  if (
    !candidate
    || !candidate.startsWith("/")
    || candidate.startsWith("//")
    || candidate.includes("\\")
    || /%5c/i.test(candidate)
    || /[\u0000-\u001f\u007f]/.test(candidate)
  ) {
    return fallback;
  }

  try {
    const parsed = new URL(candidate, INTERNAL_ORIGIN);
    if (parsed.origin !== INTERNAL_ORIGIN) return fallback;
    return `${parsed.pathname}${parsed.search}${parsed.hash}`;
  } catch {
    return fallback;
  }
}
