"use client";

// Bottom navigation for phone widths. The sidebar is display:none at ≤760px,
// so without this bar mobile users had no way to move between dashboard
// sections. Mirrors the Flutter app's LinkBottomNav (same five destinations)
// and reuses the sidebar's primaryNav so the two navs never drift apart.
// Notifications and Settings stay reachable via the top header (bell +
// account menu).
import Link from "next/link";
import { usePathname } from "next/navigation";
import { primaryNav } from "@/components/dashboard/DashboardSidebar";

export function DashboardMobileNav() {
  const pathname = usePathname();

  const isActive = (href: string) =>
    href === "/dashboard" ? pathname === href : pathname === href || pathname.startsWith(`${href}/`);

  return (
    <nav className="mobile-bottom-nav" aria-label="Primary">
      {primaryNav.map((item) => (
        <Link
          key={item.href}
          href={item.href}
          className={`mobile-nav-item${isActive(item.href) ? " active" : ""}`}
        >
          {item.icon}
          <span>{item.label}</span>
        </Link>
      ))}
    </nav>
  );
}
