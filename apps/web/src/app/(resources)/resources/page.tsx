import Link from "next/link";
import { ResourcesChrome } from "@/components/public/ResourcesChrome";

export const metadata = {
  title: "Student guides | Nexora",
  description:
    "Practical resources for finding and winning better opportunities — hackathons, internships, research, freelance, and proof-of-work profiles.",
};

const guides = [
  { tag: "Hackathons", title: "Best hackathons for students", desc: "Where to look, what to check, and how to choose events worth your time.", slug: "best-hackathons-for-students" },
  { tag: "Internships", title: "Internships for college students", desc: "Find credible roles, prepare stronger applications, and track follow-ups.", slug: "internships-for-college-students" },
  { tag: "Research", title: "How to find research programs as an undergraduate", desc: "Learn where research opportunities hide and how to prepare a credible application.", slug: "find-research-programs-undergraduate" },
  { tag: "Volunteer", title: "Volunteer opportunities for students in India", desc: "Find meaningful service work that builds responsibility, confidence and proof.", slug: "volunteer-opportunities-students-india" },
  { tag: "Freelance", title: "Freelance work ideas for students", desc: "Begin with realistic services, small projects and portfolio-building work.", slug: "freelance-work-ideas-for-students" },
  { tag: "Profile", title: "How to build a proof-of-work student profile", desc: "Replace vague claims with projects, links, outcomes and visible progress.", slug: "build-proof-of-work-student-profile" },
];

export default function ResourcesIndexPage() {
  return (
    <ResourcesChrome>
      <section className="nx-page-hero">
        <p className="nx-kicker">Student guides</p>
        <h1>Practical resources for finding and winning better opportunities.</h1>
        <p>
          Start with the guides below to discover stronger student opportunities, build proof, and
          turn scattered links into a focused growth path.
        </p>
      </section>
      <section className="nx-section">
        <div className="nx-resource-grid">
          {guides.map((g) => (
            <article className="nx-card" key={g.slug}>
              <small>{g.tag}</small>
              <h3>{g.title}</h3>
              <p>{g.desc}</p>
              <Link className="nx-card-link" href={`/resources/${g.slug}`}>
                Read guide
              </Link>
            </article>
          ))}
        </div>
      </section>
      <section className="nx-cta">
        <div>
          <h2>Use the guides, then act inside Nexora.</h2>
          <p>
            Learn how to compare options, save the right links, track applications and build a
            stronger student profile.
          </p>
        </div>
        <Link className="nx-btn" href="/register">
          Get started
        </Link>
      </section>
    </ResourcesChrome>
  );
}
