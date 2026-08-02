import { CategoryListing } from "@/components/public/CategoryListing";

export const metadata = {
  title: "Nexora | Volunteer Opportunities for Students",
  description:
    "Volunteer opportunities for students — being curated now. Meanwhile, browse the full live feed aggregated from 7 platforms.",
};

export default function VolunteerOpportunitiesPage() {
  return (
    <CategoryListing
      title="Volunteer Opportunities"
      subtitle="Volunteering is strongest when it creates real service, practical learning, and proof of responsibility without pretending to be employment."
      category="Volunteer"
      categoryLabel="volunteer opportunities"
      variant="cta"
      recentHeading="Recently added across Nexora"
      cards={[
        {
          kicker: "Impact",
          heading: "Understand the need",
          body: "Choose volunteer work where the mission, beneficiary, time commitment, and expected contribution are clear before you join.",
        },
        {
          kicker: "Reliability",
          heading: "Treat it like a commitment",
          body: "Track dates, responsibilities, deliverables, and supervisor feedback. Reliability is often the strongest signal volunteer work can create.",
        },
        {
          kicker: "Reflection",
          heading: "Capture what changed",
          body: "Document outcomes, lessons, and artifacts respectfully. Good volunteer proof highlights contribution without exploiting the community served.",
        },
      ]}
    />
  );
}
