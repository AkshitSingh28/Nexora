import { SectionShell } from "@/components/public/sections/SectionShell";
import { CtaBand } from "@/components/public/sections/CtaBand";

export const metadata = {
  title: "Nexora | Open Beta",
  description:
    "Nexora is in open beta: everything is free, feedback shapes the roadmap, and early users get heard first.",
};

export default function BetaPage() {
  return (
    <main>
      <section className="hero container" style={{ paddingBottom: 24 }}>
        <div className="page-intro reveal" style={{ marginBottom: 0 }}>
          <div className="nx-kicker">Open beta</div>
          <h1>Early, free, and listening.</h1>
          <p style={{ marginTop: 16 }}>
            Nexora is in open beta. That&apos;s not a marketing label — it changes what you can
            expect, so here it is plainly.
          </p>
        </div>
      </section>

      <SectionShell kicker="What beta means" heading="The honest deal" align="left">
        <div className="public-grid">
          <article className="public-card reveal">
            <div className="card-kicker">Free</div>
            <h2>Everything is free</h2>
            <p>
              The feed, tracker, profiles, and freelance tools have no paid tier and no payment
              features at all. If that ever changes, beta users hear it here first.
            </p>
          </article>
          <article className="public-card reveal">
            <div className="card-kicker">Evolving</div>
            <h2>Things improve weekly</h2>
            <p>
              Rough edges exist. The upside: fixes ship fast, and the{" "}
              <a href="/roadmap" style={{ color: "var(--brand-blue)" }}>roadmap</a> is public, so
              you can see what&apos;s moving.
            </p>
          </article>
          <article className="public-card reveal">
            <div className="card-kicker">Heard</div>
            <h2>Feedback actually routes</h2>
            <p>
              Beta feedback goes straight to the team via the{" "}
              <a href="/contact" style={{ color: "var(--brand-blue)" }}>contact page</a> or
              support. The best of it ends up quoted — with your permission — on this site.
            </p>
          </article>
        </div>
      </SectionShell>

      <CtaBand
        heading="Join the beta"
        sub="Create a free account, use it for real, and tell us what's broken or missing."
        primaryHref="/register"
        primaryLabel="Create free account"
        secondaryHref="/contact"
        secondaryLabel="Send feedback"
      />
    </main>
  );
}
