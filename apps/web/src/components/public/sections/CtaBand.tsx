// Glow-panel closing CTA. Replaces the per-page ad-hoc CTA blocks.
import Link from "next/link";

type CtaBandProps = {
  heading: string;
  sub?: string;
  primaryHref: string;
  primaryLabel: string;
  secondaryHref?: string;
  secondaryLabel?: string;
};

export function CtaBand({
  heading,
  sub,
  primaryHref,
  primaryLabel,
  secondaryHref,
  secondaryLabel,
}: CtaBandProps) {
  return (
    <section className="nx-section container">
      <div className="nx-cta-band reveal">
        <h2 className="nx-heading">{heading}</h2>
        {sub ? <p className="nx-sub">{sub}</p> : null}
        <div className="nx-cta-actions">
          <Link href={primaryHref} className="btn btn-signup nx-btn-lg">
            {primaryLabel}
          </Link>
          {secondaryHref && secondaryLabel ? (
            <Link href={secondaryHref} className="btn btn-login nx-btn-lg">
              {secondaryLabel}
            </Link>
          ) : null}
        </div>
      </div>
    </section>
  );
}
