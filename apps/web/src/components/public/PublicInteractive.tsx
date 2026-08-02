"use client";

// Shared content-page interactivity ported from public-ui.js: collapsible
// accordions (incl. legacy .faq-item markup), accordion search filtering,
// tab/stepper switching, auto-playing mini-kanban, and generic chip filters.
// Mounted in the marketing layout; every routine is a no-op when its markup is
// absent, so it is safe on any page.
import { useEffect } from "react";
import { usePathname } from "next/navigation";
import { prefersReducedMotion } from "@/lib/hooks/useReducedMotion";

export function PublicInteractive() {
  const pathname = usePathname();

  useEffect(() => {
    const timers: number[] = [];

    function setupAccordions() {
      document.querySelectorAll<HTMLElement>(".faq-item").forEach((item) => {
        if (item.dataset.accInit) return;
        const head = item.querySelector<HTMLElement>(".faq-q");
        if (!head) return;
        item.dataset.accInit = "1";
        item.classList.add("acc-item");
        head.classList.add("acc-head");
        head.setAttribute("role", "button");
        head.setAttribute("tabindex", "0");
        const body = item.querySelector(".faq-a");
        if (body) body.classList.add("acc-body");
        const chev = document.createElement("span");
        chev.className = "acc-chevron";
        chev.innerHTML =
          '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 9l6 6 6-6"/></svg>';
        head.appendChild(chev);
      });

      document.querySelectorAll<HTMLElement>(".acc-head").forEach((head) => {
        if (head.dataset.accBound) return;
        head.dataset.accBound = "1";
        const toggle = () => head.closest(".acc-item")?.classList.toggle("open");
        head.addEventListener("click", toggle);
        head.addEventListener("keydown", (e) => {
          if (e.key === "Enter" || e.key === " ") {
            e.preventDefault();
            toggle();
          }
        });
      });

      document
        .querySelectorAll<HTMLElement>("[data-acc-scope], .content-body")
        .forEach((scope) => {
          scope.querySelector(".acc-item")?.classList.add("open");
        });
    }

    function setupAccordionSearch() {
      document.querySelectorAll<HTMLInputElement>("[data-acc-search]").forEach((input) => {
        const scope = document.querySelector(input.dataset.accSearch || "") || document;
        input.addEventListener("input", () => {
          const q = input.value.trim().toLowerCase();
          let any = false;
          scope.querySelectorAll<HTMLElement>(".acc-item").forEach((item) => {
            const match = (item.textContent || "").toLowerCase().includes(q);
            item.style.display = match ? "" : "none";
            if (match) any = true;
          });
          const empty = scope.querySelector<HTMLElement>("[data-acc-empty]");
          if (empty) empty.style.display = any ? "none" : "";
        });
      });
    }

    function setupTabs() {
      document.querySelectorAll<HTMLElement>("[data-tabs]").forEach((group) => {
        const btns = group.querySelectorAll<HTMLElement>("[data-tab]");
        const panels = group.querySelectorAll<HTMLElement>("[data-panel]");
        const activate = (name?: string) => {
          btns.forEach((b) => b.classList.toggle("active", b.dataset.tab === name));
          panels.forEach((p) => p.classList.toggle("active", p.dataset.panel === name));
        };
        btns.forEach((b) => b.addEventListener("click", () => activate(b.dataset.tab)));
        if (btns[0]) activate(btns[0].dataset.tab);
      });
    }

    function setupKanban() {
      document.querySelectorAll<HTMLElement>("[data-kanban]").forEach((board) => {
        const cols = Array.from(board.querySelectorAll<HTMLElement>(".kanban-col"));
        if (cols.length < 2) return;
        const card = document.createElement("div");
        card.className = "kanban-card";
        card.textContent = board.dataset.kanban || "NASA Space Apps";
        cols[0].appendChild(card);
        // Reduced motion: show the card resting in the first column, no autoplay.
        if (prefersReducedMotion()) return;
        let i = 0;
        const id = window.setInterval(() => {
          i = (i + 1) % cols.length;
          card.classList.remove("moving");
          void card.offsetWidth;
          cols[i].appendChild(card);
          card.classList.add("moving");
        }, 1600);
        timers.push(id);
      });
    }

    function setupFilters() {
      document.querySelectorAll<HTMLElement>("[data-filter-bar]").forEach((bar) => {
        const target = document.querySelector<HTMLElement>(bar.dataset.filterTarget || "");
        if (!target) return;
        const items = Array.from(target.children).filter((el) =>
          el.matches(".card, [data-filter-item]"),
        ) as HTMLElement[];
        const chips = bar.querySelectorAll<HTMLElement>("[data-filter]");
        const apply = (val: string) => {
          chips.forEach((c) => c.classList.toggle("active", c.dataset.filter === val));
          const v = val.toLowerCase();
          items.forEach((it) => {
            it.style.display =
              val === "All" || (it.textContent || "").toLowerCase().includes(v) ? "" : "none";
          });
        };
        chips.forEach((c) => c.addEventListener("click", () => apply(c.dataset.filter || "All")));
        apply("All");
      });
    }

    setupAccordions();
    setupAccordionSearch();
    setupTabs();
    setupKanban();
    setupFilters();

    return () => timers.forEach((id) => window.clearInterval(id));
  }, [pathname]);

  return null;
}
