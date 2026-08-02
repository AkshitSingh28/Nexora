import { ContentPage } from "@/components/public/ContentPage";

export const metadata = {
  title: "Nexora | Aarohan 2025",
  description: "Aarohan 2025 — a Nexora community initiative.",
};

export default function AarohanPage() {
  return (
    <ContentPage title="Aarohan 2025">
      <p>
        Aarohan 2025 is a Nexora community initiative focused on getting student builders into
        their first real opportunities — hackathons, internships, and projects — with guidance
        along the way.
      </p>
      <p>
        Details and dates are announced to registered members first. Create a free account and
        watch your notifications, or reach out via the <a href="/contact">contact page</a> to
        get involved as a partner or mentor.
      </p>
    </ContentPage>
  );
}
