export type TeamRole = "owner" | "admin" | "member" | "mentor";
export type MemberPresence = "online" | "away" | "offline";
export type ProjectStatus = "planning" | "active" | "at-risk" | "completed";
export type TaskStatus = "backlog" | "in-progress" | "review" | "done";
export type TaskPriority = "low" | "medium" | "high" | "urgent";
export type MeetingStatus = "scheduled" | "completed" | "cancelled";
export type ResourceType = "link" | "file" | "repository" | "design" | "document";
export type ConversationKind = "channel" | "direct";
export type NotificationKind =
  | "assignment"
  | "mention"
  | "deadline"
  | "message"
  | "meeting"
  | "system";
export type FinanceEntryKind = "expense" | "contribution";
export type FinanceEntryStatus = "open" | "settled";

export interface TeamsUserProfile {
  uid: string;
  displayName: string;
  email: string;
  avatarUrl?: string;
  title: string;
  timezone: string;
  createdAt: string;
}

export interface TeamMember {
  uid: string;
  displayName: string;
  email: string;
  role: TeamRole;
  responsibility: string;
  avatarUrl?: string;
  presence: MemberPresence;
  joinedAt: string;
}

export interface TeamSpace {
  id: string;
  name: string;
  summary: string;
  category: "college-project" | "competition" | "hackathon" | "research" | "startup";
  ownerId: string;
  inviteCode: string;
  createdAt: string;
  members: TeamMember[];
}

export interface TeamInvitation {
  id: string;
  teamId: string;
  email: string;
  role: Exclude<TeamRole, "owner">;
  responsibility: string;
  status: "pending" | "accepted" | "revoked";
  invitedBy: string;
  createdAt: string;
  expiresAt: string;
}

export interface ProjectMilestone {
  id: string;
  projectId: string;
  title: string;
  description: string;
  dueDate: string;
  status: "not-started" | "active" | "completed";
  progress: number;
}

export interface TeamTask {
  id: string;
  projectId: string;
  milestoneId?: string;
  title: string;
  description: string;
  status: TaskStatus;
  priority: TaskPriority;
  ownerId?: string;
  dueDate?: string;
  labels: string[];
  commentCount: number;
  attachmentCount: number;
  createdAt: string;
  updatedAt: string;
}

export interface Project {
  id: string;
  teamId: string;
  name: string;
  summary: string;
  status: ProjectStatus;
  startDate: string;
  deadline: string;
  progress: number;
  milestones: ProjectMilestone[];
  tasks: TeamTask[];
}

export interface Decision {
  id: string;
  meetingId: string;
  summary: string;
  rationale: string;
  decidedBy: string[];
  createdAt: string;
}

export interface ActionItem {
  id: string;
  meetingId: string;
  title: string;
  ownerId?: string;
  dueDate?: string;
  convertedTaskId?: string;
}

export interface Meeting {
  id: string;
  teamId: string;
  projectId?: string;
  title: string;
  agenda: string[];
  notes: string;
  scheduledAt: string;
  durationMinutes: number;
  status: MeetingStatus;
  attendeeIds: string[];
  decisions: Decision[];
  actionItems: ActionItem[];
}

export interface ResourceItem {
  id: string;
  teamId: string;
  projectId?: string;
  title: string;
  description: string;
  type: ResourceType;
  url: string;
  category: string;
  ownerId: string;
  createdAt: string;
}

export interface TaskComment {
  id: string;
  targetType: "task" | "meeting" | "resource";
  targetId: string;
  authorId: string;
  body: string;
  createdAt: string;
}

export interface Conversation {
  id: string;
  teamId: string;
  kind: ConversationKind;
  name: string;
  description?: string;
  participantIds: string[];
  unreadCount: number;
  lastMessageAt?: string;
}

export interface ChatMessage {
  id: string;
  conversationId: string;
  authorId: string;
  body: string;
  createdAt: string;
  editedAt?: string;
  replyToId?: string;
  reactions: Record<string, string[]>;
  attachment?: {
    name: string;
    url: string;
    contentType: string;
    size: number;
  };
  deletedAt?: string;
}

export interface TeamsNotification {
  id: string;
  uid: string;
  kind: NotificationKind;
  title: string;
  body: string;
  href?: string;
  read: boolean;
  important: boolean;
  createdAt: string;
}

export interface FinanceEntry {
  id: string;
  teamId: string;
  projectId?: string;
  kind: FinanceEntryKind;
  title: string;
  amount: number;
  paidBy: string;
  participantIds: string[];
  category: string;
  status: FinanceEntryStatus;
  receiptUrl?: string;
  createdAt: string;
  settledAt?: string;
}

export interface MentorFeedback {
  id: string;
  teamId: string;
  projectId: string;
  mentorId: string;
  topic: string;
  body: string;
  priority: "suggestion" | "important" | "blocking";
  status: "open" | "resolved";
  createdAt: string;
  resolvedAt?: string;
}

export interface WeeklyReport {
  id: string;
  teamId: string;
  projectId: string;
  weekStart: string;
  weekEnd: string;
  summary: string;
  wins: string[];
  blockers: string[];
  nextSteps: string[];
  generatedBy: "team" | "assistant";
  createdAt: string;
}

export interface ProjectDossier {
  projectId: string;
  problem: string;
  solution: string;
  implementation: string;
  impact: string;
  technologies: string[];
  updatedAt: string;
}

export interface ProjectShowcase {
  projectId: string;
  slug: string;
  published: boolean;
  headline: string;
  description: string;
  highlights: string[];
  repositoryUrl?: string;
  demoUrl?: string;
  publishedAt?: string;
}

export interface ActivityEvent {
  id: string;
  teamId: string;
  actorId: string;
  kind: "task" | "meeting" | "message" | "finance" | "feedback" | "report" | "showcase";
  text: string;
  createdAt: string;
}

export interface TeamsSnapshot {
  currentUser: TeamsUserProfile;
  teams: TeamSpace[];
  invitations: TeamInvitation[];
  activeTeamId: string;
  projects: Project[];
  meetings: Meeting[];
  resources: ResourceItem[];
  comments: TaskComment[];
  conversations: Conversation[];
  messages: ChatMessage[];
  notifications: TeamsNotification[];
  finances: FinanceEntry[];
  feedback: MentorFeedback[];
  weeklyReports: WeeklyReport[];
  dossiers: ProjectDossier[];
  showcases: ProjectShowcase[];
  activity: ActivityEvent[];
}
