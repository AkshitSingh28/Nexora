import { ContentPage } from "@/components/public/ContentPage";

export const metadata = {
  title: "Nexora | The Story Behind Nexora",
  description:
    "Learn why Nexora exists: to help student builders find better opportunities, organize applications, and prove their work with real artifacts.",
};

export default function AboutPage() {
  return (
    <ContentPage title="The Story Behind Nexora">
      <p>
        We believe that every student builder deserves a stage. Too often, incredible talent gets
        buried under generic resumes and unread cover letters. Nexora was built to fix that.
      </p>
      <h2>Our Mission</h2>
      <p>
        Our mission is simple:{" "}
        <strong>
          Bridge the gap between raw student talent and the real-world opportunities that demand it.
        </strong>{" "}
        We are building the ultimate toolchain for you to discover hackathons, manage your
        applications, and generate verified proof of work that actually impresses employers.
      </p>
      <h2>Why We Built Nexora</h2>
      <p>
        The current ecosystem is fragmented. You find a hackathon on Twitter, apply on a Google
        Form, track it in a Notion template, and put the resulting project in a hidden GitHub repo.
        The proof of your hard work is lost in the noise.
      </p>
      <p>
        Nexora brings it all together. A curated marketplace, an automated Kanban application
        tracker, and a beautiful, verifiable public profile. Stop telling people you can build.
        Start proving it.
      </p>
      <h2>The Team</h2>
      <p>
        We are a group of former hackers, organizers, and engineers who have experienced the pain of
        the opportunity grind firsthand. Built by Provaris, Nexora is engineered for the
        next generation of top-tier talent.
      </p>
    </ContentPage>
  );
}
