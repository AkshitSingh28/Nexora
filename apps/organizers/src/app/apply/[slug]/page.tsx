import { permanentRedirect } from "next/navigation";
import { publicEventUrl } from "@/lib/site";

/** Registration happens on the student-facing site, where it is written through
 *  campusEventApi and becomes visible in the organiser dashboard. */
export default async function ApplyPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  permanentRedirect(publicEventUrl(slug));
}
