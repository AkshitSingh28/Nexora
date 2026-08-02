import { describe, expect, it } from "vitest";
import { demoSnapshot } from "@/data/demo";

describe("phases 5–8 product data", () => {
  it("keeps finance entries attributable and settleable", () => {
    const openExpenses = demoSnapshot.finances.filter(
      (entry) => entry.kind === "expense" && entry.status === "open"
    );
    expect(openExpenses.length).toBeGreaterThan(0);
    expect(openExpenses.every((entry) => entry.paidBy && entry.participantIds.length > 0)).toBe(true);
  });

  it("provides mentor feedback and weekly reporting", () => {
    expect(demoSnapshot.feedback.some((item) => item.status === "open")).toBe(true);
    expect(demoSnapshot.weeklyReports[0].wins.length).toBeGreaterThan(0);
    expect(demoSnapshot.weeklyReports[0].nextSteps.length).toBeGreaterThan(0);
  });

  it("connects the dossier and showcase to the active project", () => {
    const projectId = demoSnapshot.projects[0].id;
    expect(demoSnapshot.dossiers.find((item) => item.projectId === projectId)?.problem).toBeTruthy();
    expect(demoSnapshot.showcases.find((item) => item.projectId === projectId)?.slug).toBe("aerosense");
  });
});
