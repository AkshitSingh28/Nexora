import { z } from "zod";

export const teamRoleSchema = z.enum(["owner", "admin", "member", "mentor"]);
export const taskStatusSchema = z.enum(["backlog", "in-progress", "review", "done"]);
export const taskPrioritySchema = z.enum(["low", "medium", "high", "urgent"]);

export const createTeamInputSchema = z.object({
  name: z.string().trim().min(3).max(80),
  summary: z.string().trim().min(12).max(320),
  category: z.enum(["college-project", "competition", "hackathon", "research", "startup"])
});

export const inviteMemberInputSchema = z.object({
  email: z.email(),
  role: teamRoleSchema.exclude(["owner"]),
  responsibility: z.string().trim().min(2).max(120)
});

export const createProjectInputSchema = z.object({
  name: z.string().trim().min(3).max(100),
  summary: z.string().trim().min(12).max(500),
  startDate: z.iso.date(),
  deadline: z.iso.date()
}).refine((input) => input.deadline >= input.startDate, {
  message: "Deadline must be on or after the start date.",
  path: ["deadline"]
});

export const createTaskInputSchema = z.object({
  projectId: z.string().min(1),
  title: z.string().trim().min(3).max(140),
  description: z.string().trim().max(1000).default(""),
  priority: taskPrioritySchema,
  ownerId: z.string().optional(),
  dueDate: z.iso.date().optional()
});

export const createMeetingInputSchema = z.object({
  title: z.string().trim().min(3).max(120),
  scheduledAt: z.string().datetime(),
  durationMinutes: z.number().int().min(15).max(480),
  agenda: z.array(z.string().trim().min(2).max(200)).min(1)
});

export const createResourceInputSchema = z.object({
  title: z.string().trim().min(2).max(120),
  description: z.string().trim().max(300).default(""),
  type: z.enum(["link", "file", "repository", "design", "document"]),
  url: z.url(),
  category: z.string().trim().min(2).max(60)
});

export const sendMessageInputSchema = z.object({
  conversationId: z.string().min(1),
  body: z.string().trim().min(1).max(4000),
  replyToId: z.string().optional()
});
