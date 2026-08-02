import Link from "next/link";
import { ContentPage } from "@/components/public/ContentPage";

export const metadata = { title: "Nexora | Frequently Asked Questions" };

const faqs = [
  {
    q: "Is Nexora completely free for students?",
    a: "Yes. Creating a profile, applying to opportunities, and using the Kanban tracker will always be 100% free for students and builders. We monetize by charging organizers to feature their events.",
  },
  {
    q: "How do I get my GitHub projects to show up on my profile?",
    a: 'Inside the app, go to Settings > Integrations and click "Connect GitHub". We will automatically sync your public repositories and allow you to feature the best ones on your Nexora profile.',
  },
  {
    q: "Can I host my own college hackathon on Nexora?",
    a: "Absolutely! We provide a free suite of tools for student organizers. You can collect applications, review submissions, and manage attendees all through our Organizer Portal.",
  },
  {
    q: "What happens if an organizer doesn't respond to my application?",
    a: 'Our system tracks response rates. Organizers who consistently "ghost" applicants are penalized in our ranking algorithm and eventually removed from the platform. We ensure you get closure on your applications.',
  },
];

export default function FaqPage() {
  return (
    <ContentPage title="Frequently Asked Questions" reveal={false}>
      <p>Everything you need to know about how Nexora works, billing, and profile management.</p>
      <div className="acc-search-wrap">
        <input
          type="text"
          className="search-input"
          placeholder="Search questions…"
          data-acc-search=".content-body"
          aria-label="Search FAQ"
        />
      </div>
      <div data-acc-empty style={{ display: "none", color: "var(--text-muted)", padding: "16px 0" }}>
        No questions match your search. Try a different keyword or{" "}
        <Link href="/support" style={{ color: "var(--brand-blue)" }}>
          contact support
        </Link>
        .
      </div>
      {faqs.map((f) => (
        <div className="faq-item" key={f.q}>
          <div className="faq-q">{f.q}</div>
          <div className="faq-a">{f.a}</div>
        </div>
      ))}
    </ContentPage>
  );
}
