import { CategoryListing } from "@/components/public/CategoryListing";

export const metadata = {
  title: "Nexora | Internships for Students",
  description:
    "Live internships aggregated daily from Adzuna, Jobicy, The Muse and more — searchable, with stipend details and one-click tracking.",
};

export default function InternshipsPage() {
  return (
    <CategoryListing
      title="Internships"
      subtitle="These listings arrive daily from Adzuna, Jobicy and other job platforms — with stipend and location details kept intact, and every application trackable from Saved to Offer."
      category="Internship"
      categoryLabel="internships"
      variant="browse"
      sourceIds={["adzuna", "jobicy", "themuse", "jsearch"]}
      browseHeading="Browse internships"
      browseSubtitle="Live, aggregated internships — filter by format or search by keyword."
      cards={[
        {
          kicker: "Where these come from",
          heading: "Four job platforms, one feed",
          body: "The pipeline pulls student and entry-level roles from Adzuna, Jobicy, The Muse, and JSearch every day, deduplicates them, and links to the official posting — so a role you see here is live, not archived.",
        },
        {
          kicker: "How to pick",
          heading: "Look for real ownership",
          body: "Strong internships explain the work, expected skills, mentorship model, duration, and compensation. If a listing can't tell you what you'll ship, it can't help your portfolio either.",
        },
        {
          kicker: "Follow through",
          heading: "Track every stage, automatically",
          body: "Save a role and it enters your tracker's pipeline — deadlines, recruiter replies, and next actions in one place. The Gmail auto-tracker can move stages for you.",
        },
      ]}
    />
  );
}
