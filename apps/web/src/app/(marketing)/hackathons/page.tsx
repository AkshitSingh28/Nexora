import { CategoryListing } from "@/components/public/CategoryListing";

export const metadata = {
  title: "Nexora | Hackathons for Students",
  description:
    "Live student hackathons aggregated daily from Devpost and community events — searchable, deduplicated, and tracked in one place.",
};

export default function HackathonsPage() {
  return (
    <CategoryListing
      title="Hackathons"
      subtitle="Every listing below is pulled from Devpost and community events by our daily pipeline — real submission windows, real prize pools, no expired links."
      category="Hackathon"
      categoryLabel="hackathons"
      variant="browse"
      sourceIds={["devpost"]}
      browseHeading="Browse hackathons"
      browseSubtitle="Live, aggregated hackathons — filter by format or search by keyword."
      cards={[
        {
          kicker: "Where these come from",
          heading: "Sourced from Devpost, daily",
          body: "The pipeline pulls open and upcoming hackathons from Devpost every day, keeps the original thumbnail and submission window, and links straight to the official page — you always apply at the source.",
        },
        {
          kicker: "How to pick",
          heading: "Judge the brief, not the banner",
          body: "Prefer hackathons with defined tracks, judging criteria, and mentor access. Vague themes are harder to plan for and harder to showcase later — the brief tells you more than the prize pool.",
        },
        {
          kicker: "After the event",
          heading: "Turn the weekend into proof",
          body: "Save your demo link, repository, and pitch deck to your Nexora profile while they're fresh. A tracked hackathon with shipped evidence beats a line on a resume.",
        },
      ]}
    />
  );
}
