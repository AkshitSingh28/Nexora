import { CategoryListing } from "@/components/public/CategoryListing";

export const metadata = {
  title: "Nexora | Competitions for Students",
  description:
    "Live competitions aggregated daily from Kaggle and Codeforces — data science challenges and rated contests, searchable in one feed.",
};

export default function CompetitionsPage() {
  return (
    <CategoryListing
      title="Competitions"
      subtitle="Data science challenges from Kaggle and rated rounds from Codeforces land here every day — real deadlines, real leaderboards, linked straight to the source."
      category="Competition"
      categoryLabel="competitions"
      variant="browse"
      sourceIds={["kaggle", "codeforces"]}
      browseHeading="Browse competitions"
      browseSubtitle="Live, aggregated competitions — filter by format or search by keyword."
      cards={[
        {
          kicker: "Where these come from",
          heading: "Kaggle and Codeforces, daily",
          body: "The pipeline pulls active Kaggle competitions (with prize details) and upcoming Codeforces rounds each day. You compete on the platform itself — Nexora keeps the radar and the record.",
        },
        {
          kicker: "Strategy",
          heading: "Design around judging",
          body: "Winning entries match the rubric. Read eligibility, team size, and evaluation criteria before investing time — then build a submission checklist around exactly that.",
        },
        {
          kicker: "Portfolio",
          heading: "Convert results into proof",
          body: "Win or not, document the prompt, your approach, and the final artifact. A ranked finish with a public notebook or repo is durable career evidence — save it to your profile.",
        },
      ]}
    />
  );
}
