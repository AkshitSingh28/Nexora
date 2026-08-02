import { PublicShowcase } from "@/components/public-showcase";

export default async function ShowcasePage({
  params
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  return <PublicShowcase slug={slug} />;
}
