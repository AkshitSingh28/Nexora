import { permanentRedirect } from "next/navigation";
import { publicEventUrl } from "@/lib/site";

/** Public event pages live on the student-facing site, which is what the Nexora app and
 *  search engines already point at. This route only forwards to the real page. */
export default async function OpportunityPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  permanentRedirect(publicEventUrl(slug));
}
