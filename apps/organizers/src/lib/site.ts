/** The student-facing Nexora site. Public event pages and registration live there, not on the
 *  organiser domain, so there is a single public source of truth for every campus event. */
export const PUBLIC_SITE_URL = process.env.NEXT_PUBLIC_PUBLIC_SITE_URL || "https://tonexora.com";

export function publicEventUrl(slug: string) {
  return `${PUBLIC_SITE_URL}/campus-events/${slug}`;
}

export const PUBLIC_EVENTS_URL = `${PUBLIC_SITE_URL}/campus-events`;
