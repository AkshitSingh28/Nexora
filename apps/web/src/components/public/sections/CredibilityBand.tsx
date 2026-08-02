// Early-feedback band: clearly-labeled beta feedback + verifiable fact chips.
// HARD RULE: renders nothing when no quotes are provided — never ship placeholder
// or invented testimonials. Quotes are real beta feedback supplied by the team.
type Quote = {
  text: string;
  attribution: string;
  context?: string;
};

type CredibilityBandProps = {
  quotes: Quote[];
  facts?: string[];
};

export function CredibilityBand({ quotes, facts = [] }: CredibilityBandProps) {
  if (!quotes.length) return null;

  return (
    <section className="nx-section container">
      <div className="nx-section-head nx-section-head--center reveal">
        <div className="nx-kicker">Early feedback from beta users</div>
        <h2 className="nx-heading">What early builders are saying</h2>
      </div>
      <div className="nx-quote-grid">
        {quotes.map((q) => (
          <figure className="nx-quote-card reveal" key={q.attribution + q.text.slice(0, 24)}>
            <blockquote>“{q.text}”</blockquote>
            <figcaption>
              <span className="nx-quote-name">{q.attribution}</span>
              {q.context ? <span className="nx-quote-context">{q.context}</span> : null}
            </figcaption>
          </figure>
        ))}
      </div>
      {facts.length ? (
        <div className="nx-fact-chips reveal">
          {facts.map((f) => (
            <span className="nx-fact-chip" key={f}>
              {f}
            </span>
          ))}
        </div>
      ) : null}
    </section>
  );
}
