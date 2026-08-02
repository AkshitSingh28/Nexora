import Link from "next/link";

export const metadata = {
  title: "Student Projects and Proof-of-Work Profiles | Nexora",
};

const projects = [
  { level: "Beginner", title: "Campus Opportunity Tracker", text: "Build a simple board that tracks deadlines, official links, status, and notes for student opportunities.", tags: ["SHEETS", "NO-CODE", "SYSTEMS"] },
  { level: "Intermediate", title: "AI Resume Feedback Tool", text: "Create a workflow that reviews resumes against role requirements and suggests practical improvements.", tags: ["AI", "CAREER", "PORTFOLIO"] },
  { level: "Intermediate", title: "Student Skill Map", text: "Design a public skill map that connects learning tracks, project proof, and internship readiness.", tags: ["DESIGN", "RESEARCH", "PROFILE"] },
  { level: "Advanced", title: "NGO Impact Dashboard", text: "Analyze social-impact program data and convert insights into a clear dashboard and case study.", tags: ["DATA", "IMPACT", "AAROHAN"] },
  { level: "Beginner", title: "Portfolio Case Study Page", text: "Turn one project into a polished case study with problem, process, output, and learnings.", tags: ["WRITING", "PROOF", "PORTFOLIO"] },
  { level: "Team", title: "Hackathon Team Kit", text: "Create templates for team roles, submission planning, demo scripts, and post-event documentation.", tags: ["TEAM", "HACKATHON", "EXECUTION"] },
];

const filters = ["All", "Beginner", "Intermediate", "Advanced", "AI", "Data", "Design", "Portfolio", "Team"];

export default function PublicProjectsPage() {
  return (
    <>
      <header className="main-header container">
        <Link href="/" className="brand">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/nexora-logo-mark-new.png" alt="Nexora Logo" />
          <span className="brand-text">NEXORA</span>
        </Link>
        <nav className="nav-links">
          <Link href="/opportunities">Opportunities</Link>
          <Link href="/public-projects" className="active" style={{ color: "var(--text-main)" }}>
            Projects
          </Link>
          <Link href="/roadmap">Roadmap</Link>
          <Link href="/aarohan">Aarohan</Link>
          <Link href="/about">About</Link>
        </nav>
        <div className="nav-actions" style={{ display: "flex", gap: 16 }}>
          <Link href="/login" className="btn-secondary" style={{ borderColor: "transparent" }}>
            Sign In
          </Link>
          <Link href="/register" className="btn-primary">
            Get Started
          </Link>
        </div>
      </header>

      <section className="py-12 text-center container">
        <div className="tagline">Project lab</div>
        <h1 className="section-title" style={{ fontSize: 48, fontWeight: 800, letterSpacing: "-2px", marginBottom: 32 }}>
          Build portfolio proof before the perfect resume exists.
        </h1>
        <p className="section-subtitle" style={{ margin: "0 auto 48px auto", fontSize: 18 }}>
          Explore practical project ideas that help students turn curiosity into visible work, public
          links, and stronger profiles.
        </p>
        <div style={{ display: "flex", gap: 16, justifyContent: "center", alignItems: "center" }}>
          <Link href="/register" className="btn-primary" style={{ padding: "16px 40px", fontSize: 14 }}>
            Start building
          </Link>
          <Link href="/resources" className="btn-secondary" style={{ padding: "16px 40px", fontSize: 14 }}>
            Read guides
          </Link>
        </div>
      </section>

      <section className="container" style={{ paddingBottom: 120 }}>
        <div className="project-filter" data-filter-bar data-filter-target=".grid-3">
          {filters.map((f) => (
            <button className="pfilter" data-filter={f} key={f}>
              {f}
            </button>
          ))}
        </div>
        <div className="grid-3">
          {projects.map((p) => (
            <div className="card" key={p.title}>
              <span className="badge" style={{ borderColor: "transparent", paddingLeft: 0 }}>
                {p.level}
              </span>
              <h3 className="card-title">{p.title}</h3>
              <p className="card-text mb-4">{p.text}</p>
              <div style={{ fontSize: 12, fontWeight: 600, color: "var(--text-muted)", borderTop: "1px solid var(--border-color)", paddingTop: 16, display: "flex", gap: 12 }}>
                {p.tags.map((t) => (
                  <span key={t}>{t}</span>
                ))}
              </div>
            </div>
          ))}
        </div>
      </section>

      <footer className="main-footer container">
        <div className="footer-logo">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/nexora-logo-mark-new.png" alt="Nexora Logo" style={{ width: 24, opacity: 0.5 }} />
        </div>
        <div className="footer-text">
          Copyright &copy; 2026 Provaris. Projects turn student intent into visible proof.
        </div>
        <div className="footer-text">
          <Link href="/opportunities">Opportunities</Link> &nbsp;|&nbsp; <Link href="/roadmap">Roadmap</Link>{" "}
          &nbsp;|&nbsp; <Link href="/aarohan">Aarohan</Link> &nbsp;|&nbsp; <Link href="/about">About</Link>
        </div>
      </footer>
    </>
  );
}
