// Content for the resources/SEO guide articles, ported verbatim from the
// resources/*.html pages. Rendered by /resources/[slug].
export type ArticleSection = { heading: string; body?: string; list?: string[] };
export type ArticleLink = { href: string; label: string };
export type Article = {
  slug: string;
  kicker: string;
  title: string;
  lede: string;
  sections: ArticleSection[];
  links: ArticleLink[];
};

export const articles: Article[] = [
  {
    slug: "best-hackathons-for-students",
    kicker: "Hackathon guide",
    title: "Best hackathons for students: how to find events worth your time.",
    lede: "For students, a good hackathon is more than a prize pool. It should help you build proof, meet collaborators, learn quickly and create something you can show after the event ends.",
    sections: [
      { heading: "What to check before joining", body: "Look for a clear official website, organizer identity, eligibility, team size, dates, judging criteria, submission format and rules. If the official source is unclear or the registration link is broken, treat the event carefully before sharing personal details." },
      { heading: "Strong student hackathon themes", body: "AI tools, sustainability, education, healthcare, fintech, cybersecurity, open source, accessibility and productivity products are useful themes because they can become portfolio projects. Choose problems where you can show a working demo and explain your decisions." },
      { heading: "How to prepare better", list: ["Keep your GitHub, demo template and pitch deck ready before the event.", "Choose a small problem that can be solved clearly within the hackathon time.", "Define team roles early: product, design, frontend, backend, research and pitch.", "Document your build process so the project can become proof of work later."] },
      { heading: "Use Nexora to stay organized", body: "Nexora helps students discover hackathons, save official links, compare eligibility and track applications. Instead of losing opportunities across chat groups and bookmarks, keep your hackathon pipeline in one place." },
    ],
    links: [
      { href: "/hackathons", label: "Explore hackathons" },
      { href: "/opportunities", label: "View all opportunities" },
      { href: "/resources", label: "More resources" },
    ],
  },
  {
    slug: "internships-for-college-students",
    kicker: "Internship guide",
    title: "Internships for college students: how to find better openings and apply smarter.",
    lede: "A strong internship search is not just about sending more applications. It is about finding credible roles, matching them to your skills, and tracking every step so you can improve with each attempt.",
    sections: [
      { heading: "Where to find internships", body: "Start with official company career pages, university placement updates, government internship portals, startup hiring pages, LinkedIn posts, founder announcements, student communities and curated opportunity platforms like Nexora. Always prefer the official application source when available." },
      { heading: "What makes an internship credible?", body: "A good listing should clearly mention the role, responsibilities, duration, mode, location, eligibility, stipend or compensation status and application process. Be cautious with listings that ask students to pay money or promise guaranteed selection." },
      { heading: "How to improve your application", list: ["Match your resume projects to the role instead of sending the same resume everywhere.", "Add GitHub, LinkedIn, portfolio or writing links where relevant.", "Write a short, specific note about why you fit the role.", "Track applications, deadlines, status and follow-up dates."] },
      { heading: "Use Nexora as your internship workflow", body: "Nexora helps college students discover internships, save official sources and manage applications from search to follow-up. The goal is to make your internship hunt less scattered and more intentional." },
    ],
    links: [
      { href: "/internships", label: "Explore internships" },
      { href: "/opportunities", label: "View all opportunities" },
      { href: "/resources", label: "More resources" },
    ],
  },
  {
    slug: "find-research-programs-undergraduate",
    kicker: "Research guide",
    title: "How to find research programs as an undergraduate.",
    lede: "Research opportunities are not limited to students with perfect resumes. Many undergraduate programs value curiosity, consistency, basic technical ability and a clear reason for wanting to explore a field.",
    sections: [
      { heading: "Where research opportunities appear", body: "Check university department pages, lab websites, professor announcements, national institutes, summer research programs, fellowship pages, conference student programs and official scholarship portals. Many opportunities are published quietly, so a regular search routine matters." },
      { heading: "Prepare before you email", body: "Read at least one recent paper or project page from the lab. Write a short note explaining your background, what you understood, why the work interests you and what you can contribute. Attach a focused resume and include links to projects, writing or code if you have them." },
      { heading: "What improves your chances", list: ["A clear area of interest instead of “any research opportunity”.", "Basic evidence of skill: code, notes, reports, experiments or reading summaries.", "A realistic timeline and availability.", "Respectful follow-ups after one or two weeks."] },
      { heading: "Track research programs in Nexora", body: "Nexora’s research program category helps students organize official links, deadlines, eligibility and application progress so serious opportunities do not disappear inside bookmarks or chat groups." },
    ],
    links: [
      { href: "/research-programs", label: "Explore research programs" },
      { href: "/opportunities", label: "View all opportunities" },
      { href: "/resources", label: "More student guides" },
    ],
  },
  {
    slug: "volunteer-opportunities-students-india",
    kicker: "Volunteer guide",
    title: "Volunteer opportunities for students in India: how to choose meaningful work.",
    lede: "Volunteering can build communication, ownership and real-world confidence. The best volunteer work gives students responsibility, learning and a visible contribution instead of just a certificate.",
    sections: [
      { heading: "Good volunteer areas for students", body: "Education support, climate action, local community work, accessibility, public health awareness, open-source documentation, event operations, fundraising support and digital help for nonprofits are strong starting points. Choose work that matches your skills and available time." },
      { heading: "Check credibility before joining", body: "Look for the organization’s official website, clear contact details, role description, expected hours, location or remote mode, supervision process and safety guidelines. Avoid any opportunity that asks for unnecessary fees or personal information without a clear reason." },
      { heading: "Turn volunteering into proof", list: ["Keep a simple log of responsibilities, hours and outcomes.", "Save public links, event pages or certificates where available.", "Write a short reflection on what you learned and improved.", "Ask for a reference only after doing consistent work."] },
      { heading: "Use Nexora to organize volunteer paths", body: "Nexora can help students discover volunteer opportunities, compare official sources and track applications alongside internships, hackathons and research programs." },
    ],
    links: [
      { href: "/volunteer-opportunities", label: "Explore volunteer opportunities" },
      { href: "/opportunities", label: "View all opportunities" },
      { href: "/resources", label: "More student guides" },
    ],
  },
  {
    slug: "freelance-work-ideas-for-students",
    kicker: "Freelance guide",
    title: "Freelance work ideas for students: start small, build proof, grow carefully.",
    lede: "Freelancing as a student should begin with manageable work. The goal is not to look like an agency on day one. The goal is to deliver useful outcomes, learn client communication and build credible proof.",
    sections: [
      { heading: "Student-friendly freelance ideas", body: "Begin with services that match your current ability: landing pages, small websites, poster design, resume design, social media creatives, short-form video editing, Notion setup, spreadsheet automation, data cleaning, tutoring, content writing, basic app prototypes, portfolio websites and GitHub documentation." },
      { heading: "How to choose your first service", body: "Pick one service that can be explained clearly, delivered in a week and shown through before-and-after examples. A narrow offer is easier to sell than “I can do everything”. Students should also avoid projects that require advanced legal, financial or security responsibility too early." },
      { heading: "Build trust before chasing scale", list: ["Create two or three sample projects before pitching.", "Write a clear scope, timeline and deliverables list.", "Communicate progress before the client asks.", "Save testimonials, screenshots and public links as proof."] },
      { heading: "Nexora and student freelance pathways", body: "Nexora is designed to help students move from learning to proof to practical work. The freelance section supports student-friendly pathways and helps connect opportunity discovery with visible skills." },
    ],
    links: [
      { href: "/freelance", label: "Explore freelance" },
      { href: "/projects", label: "Build proof" },
      { href: "/resources", label: "More student guides" },
    ],
  },
  {
    slug: "build-proof-of-work-student-profile",
    kicker: "Profile guide",
    title: "How to build a proof-of-work student profile.",
    lede: "A proof-of-work profile is a practical answer to the question: “What have you actually built, tried, learned or contributed?” It helps students stand out when marks alone do not explain their ability.",
    sections: [
      { heading: "What belongs in a proof-of-work profile?", body: "Include projects, GitHub repositories, design files, writing samples, demo videos, hackathon submissions, research notes, volunteer outcomes, certificates and links to official achievements. Every item should explain the problem, your role, the tools used and the result." },
      { heading: "Make proof easy to scan", body: "Recruiters, mentors and collaborators do not have time to decode messy portfolios. Use short titles, one-line outcomes, clear links and a small number of strong examples. Three well-explained projects are better than ten unclear ones." },
      { heading: "Proof checklist for students", list: ["One public profile link that stays updated.", "GitHub or portfolio links for technical work.", "LinkedIn for professional context and networking.", "Resume versions matched to internships, hackathons or research.", "Notes on what changed after feedback or iteration."] },
      { heading: "Build your profile with Nexora", body: "Nexora helps students connect opportunity discovery with profile growth. Save opportunities, track progress, add links and turn your work into a clearer signal for internships, teams and future freelance pathways." },
    ],
    links: [
      { href: "/projects", label: "Explore projects" },
      { href: "/students", label: "For students" },
      { href: "/resources", label: "More student guides" },
    ],
  },
  {
    slug: "best-hackathons-for-students-india",
    kicker: "Hackathon guide",
    title: "Best hackathons for students in India: how to find the right ones.",
    lede: "The best hackathon is not always the largest one. For students, the right hackathon is credible, beginner-friendly enough to attempt, challenging enough to build proof, and connected to a theme that can become part of your portfolio.",
    sections: [
      { heading: "What makes a hackathon worth joining?", body: "Before applying, check the official organizer page, eligibility, dates, team size, judging criteria, prize details and submission format. Avoid events with unclear rules, missing organizer identity, broken application links or unrealistic promises. A useful hackathon should help you build something visible even if you do not win." },
      { heading: "Good hackathon themes for students", body: "AI, climate, health-tech, fintech, education, cybersecurity, open source, productivity tools and social impact are strong themes because they let you show real problem-solving. Choose a theme where you can create a working demo, document decisions and explain what you learned." },
      { heading: "How to prepare before registration", list: ["Create a short team introduction with skills, roles and project interests.", "Prepare GitHub, Figma, demo video and presentation templates early.", "Pick a simple problem statement that can be prototyped within the event time.", "Study previous winners to understand the expected level of detail."] },
      { heading: "Use Nexora to track hackathons", body: "Nexora helps students discover hackathons, save official source links and track applications in one place. Instead of losing event links across messages and posts, build a clean application pipeline and keep proof ready." },
    ],
    links: [
      { href: "/hackathons", label: "Explore hackathons" },
      { href: "/opportunities", label: "View all opportunities" },
      { href: "/resources", label: "More student guides" },
    ],
  },
  {
    slug: "best-internship-websites-college-students",
    kicker: "Internship guide",
    title: "Best internship websites for college students: where to search and what to check.",
    lede: "Students often waste time applying randomly. A better approach is to search across trusted sources, verify the company page, and track every application with notes, deadlines and follow-up status.",
    sections: [
      { heading: "Where students should look first", body: "Start with company career pages, university placement notices, official government portals, startup hiring pages, LinkedIn job posts, founder posts, open-source communities and student-focused opportunity platforms. If a listing is copied across multiple sites, trust the official company or organizer page first." },
      { heading: "How to judge an internship listing", body: "Look for role clarity, stipend or compensation details, duration, mode of work, eligibility, skills required, learning outcomes and a real application link. Be careful with listings that ask for money, promise guaranteed placement or give no company identity." },
      { heading: "Make your application easier to shortlist", list: ["Use a one-page resume with projects matched to the role.", "Add GitHub, LinkedIn, portfolio or writing links where relevant.", "Write a short custom note instead of a generic cover letter.", "Track where you applied, when you applied and what you submitted."] },
      { heading: "Use Nexora as your internship tracker", body: "Nexora helps students find internships, save official links and manage applications from discovery to follow-up. The goal is simple: fewer lost links, better decisions and more visible progress." },
    ],
    links: [
      { href: "/internships", label: "Explore internships" },
      { href: "/opportunities", label: "View all opportunities" },
      { href: "/resources", label: "More student guides" },
    ],
  },
];

export function getArticle(slug: string) {
  return articles.find((a) => a.slug === slug);
}
