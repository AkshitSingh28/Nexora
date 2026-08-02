import { permanentRedirect } from "next/navigation";
import { PUBLIC_EVENTS_URL } from "@/lib/site";

/** Organisations have no public profile surface yet — `organizations` documents carry no
 *  public slug. Until they do, this forwards to the live campus-event listing rather than
 *  rendering a placeholder profile. */
export default async function OrganizerProfilePage() {
  permanentRedirect(PUBLIC_EVENTS_URL);
}
