import { describe, expect, it } from "vitest";
import { safeInternalPath } from "@/lib/navigation";

describe("safeInternalPath", () => {
  it("preserves valid Teams routes and their invitation query", () => {
    expect(safeInternalPath("/dashboard")).toBe("/dashboard");
    expect(safeInternalPath("/invite/invite-123?token=private-token"))
      .toBe("/invite/invite-123?token=private-token");
  });

  it("falls back for external and browser-normalized redirect attempts", () => {
    expect(safeInternalPath("https://evil.example")).toBe("/dashboard");
    expect(safeInternalPath("//evil.example")).toBe("/dashboard");
    expect(safeInternalPath("/\\evil.example")).toBe("/dashboard");
    expect(safeInternalPath("/%5cevil.example")).toBe("/dashboard");
  });

  it("falls back for missing or malformed destinations", () => {
    expect(safeInternalPath(null)).toBe("/dashboard");
    expect(safeInternalPath("/\u0000dashboard")).toBe("/dashboard");
  });
});
