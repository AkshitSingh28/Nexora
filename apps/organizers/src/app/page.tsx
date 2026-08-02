import {
  ArrowRight,
  CalendarDays,
  CheckCircle2,
  ClipboardCheck,
  Globe2,
  LayoutDashboard,
  Megaphone,
  ShieldCheck,
  Sparkles,
  UsersRound
} from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { PUBLIC_EVENTS_URL } from "@/lib/site";

const capabilities = [
  { icon: CalendarDays, title: "Events publish to real students", copy: "Build the event page, timeline, eligibility rules and registration form once. Publishing puts it in front of students on the Nexora website and app." },
  { icon: UsersRound, title: "Registrations arrive complete", copy: "Every registration, team and answer to your custom questions lands in one directory you can search, filter and export." },
  { icon: ClipboardCheck, title: "Payments are verified, not guessed", copy: "Collect UPI references against each registration and mark them verified or rejected before anyone is checked in." },
  { icon: Globe2, title: "Capacity and waitlists are handled", copy: "Set capacity once. Registrations beyond it waitlist automatically, and you promote from the waitlist when a place opens." },
  { icon: ShieldCheck, title: "Every action is on the record", copy: "Edits, status changes, payment decisions, check-ins and exports are all written to a server-side audit trail." },
  { icon: LayoutDashboard, title: "Roles are explicit", copy: "Invite admins, event managers, check-in staff and viewers, each limited to the actions their responsibility requires." }
];

const previewPanels = [
  { label: "Overview", icon: LayoutDashboard },
  { label: "Events", icon: CalendarDays },
  { label: "Participants", icon: UsersRound },
  { label: "Activity", icon: CheckCircle2 },
  { label: "Organization", icon: Globe2 },
  { label: "Team & access", icon: ShieldCheck }
];

export default function LandingPage() {
  return (
    <main className="marketing">
      <nav className="marketing-nav">
        <Link className="marketing-brand" href="/"><Image src="/nexora-logo.png" alt="Nexora" width={40} height={40} priority /><span><strong>Nexora</strong><small>Organisers</small></span></Link>
        <div className="marketing-links"><a href="#why">Why Organisers</a><a href="#workspace">Workspace</a><a href="#public-pages">Public pages</a></div>
        <div className="marketing-actions"><Link className="marketing-login" href="/signin">Sign in</Link><Link className="marketing-cta-small" href="/signin?mode=signup">Create workspace <ArrowRight size={15} /></Link></div>
      </nav>

      <section className="marketing-hero">
        <div className="hero-glow hero-glow-one" /><div className="hero-glow hero-glow-two" />
        <div className="marketing-eyebrow"><Sparkles size={14} /> Built for teams that run student opportunities</div>
        <h1>One program.<br /><span>One operating record.</span></h1>
        <p>Nexora Organisers replaces scattered forms, sheets and chats with one operating workspace—from the first announcement to the final outcome.</p>
        <div className="hero-actions"><Link className="marketing-cta" href="/signin?mode=signup">Create your workspace <ArrowRight size={17} /></Link><a className="marketing-secondary" href={PUBLIC_EVENTS_URL} target="_blank" rel="noreferrer"><Globe2 size={17} /> See events running on Nexora</a></div>
        <div className="hero-proof"><span><CheckCircle2 size={15} /> Built for Indian organisers</span><span><CheckCircle2 size={15} /> Structured registration operations</span><span><CheckCircle2 size={15} /> Public event pages included</span></div>

        <div className="hero-product">
          <div className="hero-window-bar"><i /><i /><i /><span>organisers.tonexora.com/dashboard</span></div>
          <div className="hero-product-body">
            <aside>
              <div className="hero-logo-row"><Image src="/nexora-logo.png" alt="" width={27} height={27} /><strong>Nexora Organisers</strong></div>
              {previewPanels.map((item, index) => <span className={index === 0 ? "active" : ""} key={item.label}><item.icon size={13} />{item.label}</span>)}
            </aside>
            <div className="hero-dashboard">
              <div className="hero-dashboard-heading"><div><small>ORGANISER WORKSPACE</small><h2>Your events, end to end</h2><p>Create, publish, and track registrations from one place.</p></div><span className="hero-live"><i /> Product preview</span></div>
              <div className="hero-metrics"><span><UsersRound size={15} /><small>REGISTRATIONS</small><strong>—</strong></span><span><CalendarDays size={15} /><small>PUBLISHED EVENTS</small><strong>—</strong></span><span><ClipboardCheck size={15} /><small>DRAFT OR IN REVIEW</small><strong>—</strong></span></div>
              <div className="hero-progress-card"><span><strong>Your first event</strong><em>Draft</em></span><div><i /></div><small>Draft → Review → Published → Registrations</small></div>
              <div className="hero-activity"><span className="hero-activity-avatars"><i>E</i><i>P</i><i>A</i></span><span><strong>Every action written to the audit trail</strong><small>Edits, payments, check-ins and exports</small></span><CheckCircle2 size={15} /></div>
            </div>
          </div>
        </div>
      </section>

      <section className="scatter-section" id="why">
        <span className="marketing-section-label">The problem is not another missing tool</span><h2>Your program already has too many.</h2><p>Forms hold registrations. Sheets hold payment checks. WhatsApp holds updates. Nobody holds the complete operating story.</p>
        <div className="scatter-grid">{[["Google Forms","Registrations arrive without the operating context."],["Spreadsheets","Versions drift while status and ownership become unclear."],["WhatsApp","Critical participant updates disappear in conversation."],["Drive folders","Documents survive, but the decision trail does not."]].map(([title,copy]) => <div key={title}><span>{title[0]}</span><strong>{title}</strong><p>{copy}</p></div>)}</div>
      </section>

      <section className="marketing-workspace" id="workspace">
        <div className="workspace-copy"><span className="marketing-section-label">A complete organiser operating portal</span><h2>Run the event. Preserve the record.</h2><p>Nexora Organisers follows the recurring rhythm of a real campus event: publish, receive, verify, run and conclude.</p><div className="operating-loop">{["Publish","Receive","Verify","Run","Conclude"].map((item,index) => <span key={item}><i>{index + 1}</i>{item}</span>)}</div></div>
        <div className="capability-grid">{capabilities.map(({icon:Icon,title,copy}) => <article key={title}><span><Icon size={19} /></span><h3>{title}</h3><p>{copy}</p></article>)}</div>
      </section>

      <section className="marketing-showcase" id="public-pages">
        <div><span className="marketing-section-label">The public front door</span><h2>Turn internal operations into public trust.</h2><p>Publishing an event creates its public page on Nexora, where students discover it and register—on the website and in the Nexora app—without you rebuilding a separate site for every cohort.</p><a href={PUBLIC_EVENTS_URL} target="_blank" rel="noreferrer">See events running on Nexora <ArrowRight size={16} /></a></div>
        <div className="showcase-mini"><span>WHAT STUDENTS SEE</span><h3>One clear page,<br />one clear deadline.</h3><p>Eligibility, timeline, team size, fees and the registration form—published from the same event you manage in your workspace.</p><div className="showcase-mini-team"><Globe2 size={16} /> Published to tonexora.com and the Nexora app</div></div>
      </section>

      <section className="marketing-final"><span><Megaphone size={17} /></span><h2>Your team should spend time improving the program,<br />not reconciling what happened.</h2><Link className="marketing-cta" href="/signin?mode=signup">Start with Nexora Organisers <ArrowRight size={17} /></Link></section>
      <footer className="marketing-footer"><Link className="marketing-brand" href="/"><Image src="/nexora-logo.png" alt="Nexora" width={33} height={33} /><span><strong>Nexora</strong><small>Organisers</small></span></Link><p>Built for ambitious opportunity teams.</p><span>© 2026 Nexora</span></footer>
    </main>
  );
}
