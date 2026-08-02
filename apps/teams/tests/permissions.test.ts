import { describe, expect, it } from "vitest";
import { can, canViewWorkspaceArea, safeWorkspaceArea } from "@/domain/permissions";

describe("team permissions", () => {
  it("lets owners manage every workspace concern", () => {
    expect(can("owner", "manage-team")).toBe(true);
    expect(can("owner", "manage-members")).toBe(true);
    expect(can("owner", "moderate-chat")).toBe(true);
  });

  it("keeps mentors focused on feedback and communication", () => {
    expect(can("mentor", "provide-feedback")).toBe(true);
    expect(can("mentor", "use-chat")).toBe(true);
    expect(can("mentor", "manage-work")).toBe(false);
    expect(can("mentor", "view-internal")).toBe(false);
  });

  it("does not let ordinary members administer the team", () => {
    expect(can("member", "manage-work")).toBe(true);
    expect(can("member", "manage-projects")).toBe(false);
    expect(can("member", "manage-team")).toBe(false);
    expect(can("member", "manage-members")).toBe(false);
  });

  it("keeps mentor navigation inside the release-safe surface", () => {
    expect(canViewWorkspaceArea("mentor", "overview")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "projects")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "meetings")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "messages")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "mentor")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "showcase")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "team")).toBe(true);
    expect(canViewWorkspaceArea("mentor", "resources")).toBe(false);
    expect(canViewWorkspaceArea("mentor", "finance")).toBe(false);
    expect(canViewWorkspaceArea("mentor", "documentation")).toBe(false);
    expect(canViewWorkspaceArea("mentor", "settings")).toBe(false);
  });

  it("returns inaccessible deep links to overview", () => {
    expect(safeWorkspaceArea("mentor", "finance")).toBe("overview");
    expect(safeWorkspaceArea("mentor", "projects")).toBe("projects");
    expect(safeWorkspaceArea("member", "settings")).toBe("settings");
  });

  it("keeps every internal area available to owners, admins and members", () => {
    const internalAreas = [
      "overview",
      "projects",
      "meetings",
      "resources",
      "messages",
      "finance",
      "mentor",
      "documentation",
      "showcase",
      "team",
      "settings"
    ] as const;

    for (const role of ["owner", "admin", "member"] as const) {
      for (const area of internalAreas) {
        expect(canViewWorkspaceArea(role, area)).toBe(true);
      }
    }
  });
});
