import type { TeamRole } from "./models";

export type TeamAction =
  | "manage-team"
  | "manage-members"
  | "manage-projects"
  | "manage-work"
  | "manage-meetings"
  | "manage-resources"
  | "use-chat"
  | "moderate-chat"
  | "view-internal"
  | "provide-feedback";

export type WorkspaceArea =
  | "overview"
  | "projects"
  | "meetings"
  | "resources"
  | "messages"
  | "finance"
  | "mentor"
  | "documentation"
  | "showcase"
  | "team"
  | "settings";

const mentorAreas: ReadonlySet<WorkspaceArea> = new Set([
  "overview",
  "projects",
  "meetings",
  "messages",
  "mentor",
  "showcase",
  "team"
]);

const permissions: Record<TeamRole, ReadonlySet<TeamAction>> = {
  owner: new Set([
    "manage-team",
    "manage-members",
    "manage-projects",
    "manage-work",
    "manage-meetings",
    "manage-resources",
    "use-chat",
    "moderate-chat",
    "view-internal",
    "provide-feedback"
  ]),
  admin: new Set([
    "manage-members",
    "manage-projects",
    "manage-work",
    "manage-meetings",
    "manage-resources",
    "use-chat",
    "moderate-chat",
    "view-internal",
    "provide-feedback"
  ]),
  member: new Set([
    "manage-work",
    "manage-meetings",
    "manage-resources",
    "use-chat",
    "view-internal"
  ]),
  mentor: new Set(["use-chat", "provide-feedback"])
};

export function can(role: TeamRole, action: TeamAction): boolean {
  return permissions[role].has(action);
}

export function canViewWorkspaceArea(role: TeamRole, area: WorkspaceArea): boolean {
  return role !== "mentor" || mentorAreas.has(area);
}

export function safeWorkspaceArea(role: TeamRole, requested: WorkspaceArea): WorkspaceArea {
  return canViewWorkspaceArea(role, requested) ? requested : "overview";
}
