import {
  ArrowRight,
  CalendarCheck2,
  CheckCircle2,
  CircleDollarSign,
  FileCheck2,
  FolderKanban,
  Globe2,
  GraduationCap,
  LayoutDashboard,
  MessageSquareText,
  ShieldCheck,
  Sparkles,
  Users2
} from "lucide-react";
import Image from "next/image";
import Link from "next/link";

const capabilities = [
  {
    icon: CalendarCheck2,
    title: "Work stays connected",
    copy: "Projects, milestones, meetings and decisions live beside the tasks they affect."
  },
  {
    icon: CircleDollarSign,
    title: "Money stays clear",
    copy: "Track expenses, contributions, receipts and settlements without rebuilding a spreadsheet."
  },
  {
    icon: MessageSquareText,
    title: "Mentors see progress",
    copy: "Share weekly reports and turn feedback into visible, resolvable team work."
  },
  {
    icon: FileCheck2,
    title: "Documentation writes itself",
    copy: "Keep the problem, solution, implementation and impact current while the project evolves."
  },
  {
    icon: Globe2,
    title: "Projects become proof",
    copy: "Publish a polished showcase page from work your team already recorded."
  },
  {
    icon: ShieldCheck,
    title: "Every role is explicit",
    copy: "Owners, members and mentors get the right view without exposing private team context."
  }
];

export default function LandingPage() {
  return (
    <main className="marketing">
      <nav className="marketing-nav">
        <Link className="marketing-brand" href="/">
          <Image src="/nexora-logo.png" alt="Nexora" width={40} height={40} priority />
          <span><strong>Nexora</strong><small>Teams</small></span>
        </Link>
        <div className="marketing-links">
          <a href="#why">Why Teams</a>
          <a href="#workspace">Workspace</a>
          <a href="#showcase">Showcase</a>
        </div>
        <div className="marketing-actions">
          <a className="marketing-login" href="/signin">Sign in</a>
          <a className="marketing-cta-small" href="/signin?mode=signup">Start your team <ArrowRight size={15} /></a>
        </div>
      </nav>

      <section className="marketing-hero">
        <div className="hero-glow hero-glow-one" />
        <div className="hero-glow hero-glow-two" />
        <div className="marketing-eyebrow"><Sparkles size={14} /> Built for student teams that ship</div>
        <h1>One team.<br /><span>One source of truth.</span></h1>
        <p>
          Nexora Teams replaces scattered chats, sheets and screenshots with one operating
          workspace—from the first task to the final project showcase.
        </p>
        <div className="hero-actions">
          <a className="marketing-cta" href="/signin?mode=signup">Create your workspace <ArrowRight size={17} /></a>
          {/* eslint-disable-next-line @next/next/no-html-link-for-pages */}
          <a className="marketing-secondary" href="/showcase/aerosense"><Globe2 size={17} /> View the live product sample</a>
        </div>
        <div className="hero-proof">
          <span><CheckCircle2 size={15} /> Invite-only team spaces</span>
          <span><CheckCircle2 size={15} /> Built for Indian student teams</span>
          <span><CheckCircle2 size={15} /> No setup-heavy templates</span>
        </div>

        <div className="hero-product">
          <div className="hero-window-bar">
            <i /><i /><i />
            <span>teams.tonexora.com/dashboard</span>
          </div>
          <div className="hero-product-body">
            <aside>
              <div className="hero-logo-row"><Image src="/nexora-logo.png" alt="" width={27} height={27} /><strong>Nexora Teams</strong></div>
              {[
                { label: "Overview", icon: LayoutDashboard },
                { label: "Projects & tasks", icon: FolderKanban },
                { label: "Meetings", icon: CalendarCheck2 },
                { label: "Team finances", icon: CircleDollarSign },
                { label: "Mentor reports", icon: GraduationCap },
                { label: "Showcase", icon: Globe2 }
              ].map((item, index) => (
                <span className={index === 0 ? "active" : ""} key={item.label}>
                  <item.icon size={13} />
                  {item.label}
                </span>
              ))}
            </aside>
            <div className="hero-dashboard">
              <div className="hero-dashboard-heading">
                <div>
                  <small>TEAM WORKSPACE</small>
                  <h2>Good afternoon, AeroSense</h2>
                  <p>Your prototype milestone is 58% complete.</p>
                </div>
                <span className="hero-live"><i /> 4 members live</span>
              </div>
              <div className="hero-metrics">
                <span><CheckCircle2 size={15} /><small>OPEN TASKS</small><strong>4</strong></span>
                <span><CalendarCheck2 size={15} /><small>DUE THIS WEEK</small><strong>3</strong></span>
                <span><CircleDollarSign size={15} /><small>UNSETTLED</small><strong>₹4,860</strong></span>
              </div>
              <div className="hero-progress-card">
                <span><strong>Smart Campus Air Monitor</strong><em>In progress</em></span>
                <div><i /></div>
                <small>Prototype → Field validation → Final submission</small>
              </div>
              <div className="hero-activity">
                <span className="hero-activity-avatars"><i>R</i><i>K</i><i>M</i></span>
                <span><strong>Riya moved model training to Review</strong><small>Team activity · just now</small></span>
                <CheckCircle2 size={15} />
              </div>
            </div>
          </div>
        </div>
      </section>

      <section className="scatter-section" id="why">
        <span className="marketing-section-label">The problem is not another missing tool</span>
        <h2>Your team already has too many.</h2>
        <p>WhatsApp holds the discussion. Sheets hold the money. Drive holds the files. Nobody holds the complete story.</p>
        <div className="scatter-grid">
          {[
            ["WhatsApp", "Decisions disappear above 200 new messages."],
            ["Google Sheets", "Ownership changes without anyone noticing."],
            ["Drive", "Final-final-v7 becomes the project archive."],
            ["Payment screenshots", "Nobody knows who still owes whom."]
          ].map(([title, copy]) => (
            <div key={title}><span>{title[0]}</span><strong>{title}</strong><p>{copy}</p></div>
          ))}
        </div>
      </section>

      <section className="marketing-workspace" id="workspace">
        <div className="workspace-copy">
          <span className="marketing-section-label">A complete team operating portal</span>
          <h2>Run the work. Preserve the story.</h2>
          <p>
            Nexora Teams is structured around the recurring rhythm of a real student team:
            decide, assign, build, report and present.
          </p>
          <div className="operating-loop">
            {["Decide", "Assign", "Build", "Report", "Showcase"].map((item, index) => (
              <span key={item}><i>{index + 1}</i>{item}</span>
            ))}
          </div>
        </div>
        <div className="capability-grid">
          {capabilities.map(({ icon: Icon, title, copy }) => (
            <article key={title}><span><Icon size={19} /></span><h3>{title}</h3><p>{copy}</p></article>
          ))}
        </div>
      </section>

      <section className="marketing-showcase" id="showcase">
        <div>
          <span className="marketing-section-label">The natural finish line</span>
          <h2>Turn internal progress into public proof.</h2>
          <p>
            When your team is ready, publish the project story, milestones, technologies,
            repository and outcomes without reconstructing months of work.
          </p>
          {/* eslint-disable-next-line @next/next/no-html-link-for-pages */}
          <a href="/showcase/aerosense">Explore the AeroSense sample <ArrowRight size={16} /></a>
        </div>
        <div className="showcase-mini">
          <span>INTERACTIVE PRODUCT SAMPLE</span>
          <h3>Cleaner classrooms,<br />one signal at a time.</h3>
          <p>Low-cost air-quality intelligence built for Indian campuses.</p>
          <div><strong>58%</strong><small>prototype complete</small></div>
          <div className="showcase-mini-team"><Users2 size={16} /> Built by a 4-person student team</div>
        </div>
      </section>

      <section className="marketing-final">
        <span><Sparkles size={17} /></span>
        <h2>Your team should spend time building,<br />not reconstructing what happened.</h2>
        <a className="marketing-cta" href="/signin?mode=signup">Start your Nexora team <ArrowRight size={17} /></a>
      </section>

      <footer className="marketing-footer">
        <Link className="marketing-brand" href="/">
          <Image src="/nexora-logo.png" alt="Nexora" width={33} height={33} />
          <span><strong>Nexora</strong><small>Teams</small></span>
        </Link>
        <p>Built for ambitious student teams.</p>
        <span>© 2026 Nexora</span>
      </footer>
    </main>
  );
}
