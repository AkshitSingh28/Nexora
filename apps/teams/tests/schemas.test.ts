import { describe, expect, it } from "vitest";
import {
  createProjectInputSchema,
  createTeamInputSchema,
  inviteMemberInputSchema,
  sendMessageInputSchema
} from "@/domain/schemas";

describe("workspace input validation", () => {
  it("accepts a complete team definition", () => {
    expect(createTeamInputSchema.safeParse({
      name: "AeroSense",
      summary: "A student team building a low-cost air quality monitor.",
      category: "competition"
    }).success).toBe(true);
  });

  it("rejects an invalid invitation email", () => {
    expect(inviteMemberInputSchema.safeParse({
      email: "not-an-email",
      role: "member",
      responsibility: "Frontend"
    }).success).toBe(false);
  });

  it("rejects a project deadline before its start date", () => {
    expect(createProjectInputSchema.safeParse({
      name: "Submission",
      summary: "Complete every artefact required for the final submission.",
      startDate: "2026-08-10",
      deadline: "2026-08-01"
    }).success).toBe(false);
  });

  it("rejects empty chat messages", () => {
    expect(sendMessageInputSchema.safeParse({
      conversationId: "general",
      body: "   "
    }).success).toBe(false);
  });
});
