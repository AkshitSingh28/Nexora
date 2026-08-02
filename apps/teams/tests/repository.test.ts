import { describe, expect, it } from "vitest";
import type { Project, ProjectDossier, ProjectShowcase, TeamSpace } from "@/domain/models";
import {
  createProjectArtifacts,
  createPublicShowcaseProjection,
  deriveWorkspaceActivity,
  shouldSeedStarterWorkspace,
  workspaceSubscriptionPlan
} from "@/lib/firebase/repository";

const project: Project = {
  id: "project-123456",
  teamId: "team-1",
  name: "Campus Air Monitor",
  summary: "A student-built air quality monitor.",
  status: "active",
  startDate: "2026-07-01",
  deadline: "2026-08-01",
  progress: 50,
  milestones: [],
  tasks: []
};

const team: TeamSpace = {
  id: "team-1",
  name: "AeroSense",
  summary: "A student hardware and software team.",
  category: "competition",
  ownerId: "owner-1",
  inviteCode: "PRIVATE-CODE",
  createdAt: "2026-07-01T00:00:00.000Z",
  members: [{
    uid: "owner-1",
    displayName: "Akshit",
    email: "private@example.com",
    role: "owner",
    responsibility: "Product and delivery",
    presence: "online",
    joinedAt: "2026-07-01T00:00:00.000Z"
  }]
};

describe("Teams Firestore repository projections", () => {
  it("creates project companion records with a stable public slug", () => {
    const first = createProjectArtifacts(project, team.id);
    const second = createProjectArtifacts(project, team.id);

    expect(first.showcase.slug).toBe("campus-air-monitor-123456");
    expect(second.showcase.slug).toBe(first.showcase.slug);
    expect(first.showcase.published).toBe(false);
    expect(first.dossier.projectId).toBe(project.id);
  });

  it("redacts private team and account fields from public showcase documents", () => {
    const dossier: ProjectDossier = {
      projectId: project.id,
      problem: "Indoor air quality is difficult to understand.",
      solution: "A low-cost classroom monitor.",
      implementation: "Sensors and a web dashboard.",
      impact: "Students can act on unsafe conditions.",
      technologies: ["Next.js", "Firebase"],
      updatedAt: "2026-07-30T00:00:00.000Z"
    };
    const showcase: ProjectShowcase = {
      projectId: project.id,
      slug: "campus-air-monitor",
      published: true,
      headline: "Cleaner classrooms, one signal at a time",
      description: "Low-cost air quality intelligence.",
      highlights: ["Working prototype"]
    };

    const projection = createPublicShowcaseProjection(team, project, dossier, showcase);
    const serialized = JSON.stringify(projection);

    expect(projection.dossier).not.toHaveProperty("projectId");
    expect(projection.team.members[0]).toEqual({
      displayName: "Akshit",
      responsibility: "Product and delivery",
      avatarUrl: undefined
    });
    expect(serialized).not.toContain("private@example.com");
    expect(serialized).not.toContain("PRIVATE-CODE");
    expect(serialized).not.toContain("owner-1");
  });

  it("derives recent activity from persisted realtime records without exposing message text", () => {
    const activity = deriveWorkspaceActivity(team, {
      tasks: [{
        id: "task-1",
        projectId: project.id,
        title: "Validate the sensor",
        description: "",
        status: "review",
        priority: "high",
        ownerId: "owner-1",
        labels: [],
        commentCount: 0,
        attachmentCount: 0,
        createdAt: "2026-07-29T08:00:00.000Z",
        updatedAt: "2026-07-30T09:00:00.000Z"
      }],
      conversations: [{
        id: "general",
        teamId: team.id,
        kind: "channel",
        name: "general",
        participantIds: ["owner-1"],
        unreadCount: 0
      }],
      messages: [{
        id: "message-1",
        conversationId: "general",
        authorId: "owner-1",
        body: "Prototype ready",
        createdAt: "2026-07-30T10:00:00.000Z",
        reactions: {}
      }],
      finances: [],
      feedback: [],
      weeklyReports: [],
      showcases: []
    });

    expect(activity.map((item) => item.kind)).toEqual(["message", "task"]);
    expect(activity[0].text).toBe("posted in #general");
    expect(JSON.stringify(activity)).not.toContain("Prototype ready");
  });
});

describe("role-aware workspace subscriptions", () => {
  it("marks mentor-private slices ready without subscribing to them", () => {
    const plan = workspaceSubscriptionPlan("mentor");

    expect(plan.emptySlices).toEqual([
      "resources",
      "comments",
      "finances",
      "dossiers",
      "activity"
    ]);
    expect(plan.subscriptions.map(({ key }) => key)).toEqual([
      "projects",
      "tasks",
      "meetings",
      "conversations",
      "messages",
      "feedback",
      "weeklyReports",
      "showcases"
    ]);
  });

  it.each(["owner", "admin", "member"] as const)(
    "keeps every internal subscription for %s",
    (role) => {
      const plan = workspaceSubscriptionPlan(role);
      expect(plan.emptySlices).toEqual([]);
      expect(plan.subscriptions.map(({ key }) => key)).toEqual(expect.arrayContaining([
        "resources",
        "comments",
        "finances",
        "dossiers",
        "activity"
      ]));
    }
  );

  it("allows only managers to bootstrap missing starter records", () => {
    expect(shouldSeedStarterWorkspace("owner")).toBe(true);
    expect(shouldSeedStarterWorkspace("admin")).toBe(true);
    expect(shouldSeedStarterWorkspace("member")).toBe(false);
    expect(shouldSeedStarterWorkspace("mentor")).toBe(false);
    expect(shouldSeedStarterWorkspace(null)).toBe(false);
  });
});
