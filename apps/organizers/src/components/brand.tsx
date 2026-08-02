import Image from "next/image";
import Link from "next/link";

type BrandProps = {
  compact?: boolean;
  href?: string;
};

export function Brand({ compact = false, href = "/" }: BrandProps) {
  return (
    <Link className="brand" href={href} aria-label="Nexora Organisers home">
      <span className="brand-mark">
        <Image src="/nexora-logo.png" alt="" width={24} height={24} priority />
      </span>
      <span className="brand-copy">
        <span className="brand-name">Nexora</span>
        {!compact && <span className="brand-vertical">ORGANISERS</span>}
      </span>
    </Link>
  );
}
