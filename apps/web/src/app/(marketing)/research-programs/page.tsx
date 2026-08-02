import { CategoryListing } from "@/components/public/CategoryListing";

export const metadata = {
  title: "Nexora | Research Programs for Students",
  description:
    "Research programs for student builders — being curated now. Meanwhile, browse the full live feed aggregated from 7 platforms.",
};

export default function ResearchProgramsPage() {
  return (
    <CategoryListing
      title="Research Programs"
      subtitle="Research programs reward preparation: a focused interest area, a clear writing sample, and proof that you can learn independently."
      category="Research"
      categoryLabel="research programs"
      variant="cta"
      recentHeading="Recently added across Nexora"
      cards={[
        {
          kicker: "Fit",
          heading: "Choose a real question",
          body: "Look for programs aligned with a topic you can discuss in detail. A precise research interest beats a generic statement of enthusiasm.",
        },
        {
          kicker: "Preparation",
          heading: "Build a reading trail",
          body: "Maintain notes on papers, datasets, methods, and questions. These notes become stronger applications and better interview conversations.",
        },
        {
          kicker: "Output",
          heading: "Document what you learn",
          body: "Even early research can become proof through summaries, notebooks, posters, demos, or small replications of published work.",
        },
      ]}
    />
  );
}
