import {
  collection,
  doc,
  getDoc,
  getDocs,
  limit,
  onSnapshot,
  query,
  setDoc,
  updateDoc,
  where,
  writeBatch,
  type DocumentData,
  type Query,
  type QueryConstraint,
  type QueryDocumentSnapshot,
  type Unsubscribe
} from "firebase/firestore";
import { getFunctions, httpsCallable } from "firebase/functions";
import type {
  ActivityEvent,
  ChatMessage,
  Conversation,
  ConversationKind,
  FinanceEntry,
  Meeting,
  MentorFeedback,
  Project,
  ProjectDossier,
  ProjectShowcase,
  ResourceItem,
  TaskComment,
  TeamInvitation,
  TeamMember,
  TeamSpace,
  TeamTask,
  TeamsNotification,
  TeamsSnapshot,
  TeamsUserProfile,
  WeeklyReport
} from "@/domain/models";
import { TEAMS_COLLECTIONS } from "./collections";
import { getFirebaseServices } from "./client";

const FUNCTIONS_REGION = "asia-south1";

export interface WorkspaceIdentity {
  uid: string;
  displayName: string;
  email: string;
  photoURL?: string;
}

interface StoredUserProfile extends TeamsUserProfile {
  activeTeamId?: string;
  teamIds?: string[];
}

interface StoredProject extends Project {
  createdAt?: string;
}

interface StoredDossier extends ProjectDossier {
  teamId: string;
}

interface StoredShowcase extends ProjectShowcase {
  teamId: string;
  updatedAt?: string;
}

interface StoredMessage extends ChatMessage {
  teamId: string;
}

export interface PublicShowcaseProjection {
  teamId: string;
  projectId: string;
  slug: string;
  published: boolean;
  headline: string;
  description: string;
  highlights: string[];
  repositoryUrl?: string;
  demoUrl?: string;
  publishedAt?: string;
  updatedAt: string;
  project: Pick<Project, "name" | "summary" | "status" | "deadline" | "progress" | "milestones">;
  dossier: Omit<ProjectDossier, "projectId">;
  team: {
    name: string;
    category: TeamSpace["category"];
    members: Array<Pick<TeamMember, "displayName" | "responsibility" | "avatarUrl">>;
  };
}

type WorkspaceSlices = {
  profile: StoredUserProfile | null;
  team: TeamSpace | null;
  members: TeamMember[];
  invitations: TeamInvitation[];
  projects: StoredProject[];
  tasks: TeamTask[];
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
};

const WORKSPACE_SLICE_KEYS: Array<keyof WorkspaceSlices> = [
  "profile",
  "team",
  "members",
  "invitations",
  "projects",
  "tasks",
  "meetings",
  "resources",
  "comments",
  "conversations",
  "messages",
  "notifications",
  "finances",
  "feedback",
  "weeklyReports",
  "dossiers",
  "showcases",
  "activity"
];

type TeamWorkspaceSliceKey =
  | "projects"
  | "tasks"
  | "meetings"
  | "resources"
  | "comments"
  | "conversations"
  | "messages"
  | "finances"
  | "feedback"
  | "weeklyReports"
  | "dossiers"
  | "showcases"
  | "activity";

// Direct conversations need participant-aware queries and are rejected by the
// rules in this release, so every stored conversation is a team channel.
const CHANNEL_CONVERSATION_KIND: ConversationKind = "channel";

type TeamWorkspaceSubscription = {
  collectionName: (typeof TEAMS_COLLECTIONS)[keyof typeof TEAMS_COLLECTIONS];
  key: TeamWorkspaceSliceKey;
  // Security rules are not filters. When a rule reads a field beyond `teamId`,
  // a list evaluation leaves that field undefined unless the query itself
  // proves the same constraint, and Firestore rejects the whole listener.
  constraints?: readonly QueryConstraint[];
};

const MENTOR_VISIBLE_SUBSCRIPTIONS: readonly TeamWorkspaceSubscription[] = [
  { collectionName: TEAMS_COLLECTIONS.projects, key: "projects" },
  { collectionName: TEAMS_COLLECTIONS.tasks, key: "tasks" },
  { collectionName: TEAMS_COLLECTIONS.meetings, key: "meetings" },
  {
    collectionName: TEAMS_COLLECTIONS.conversations,
    key: "conversations",
    // teams_conversations_v1 grants reads only to `kind == 'channel'`, so the
    // listener has to restate it. This release exposes team channels only.
    constraints: [where("kind", "==", CHANNEL_CONVERSATION_KIND)]
  },
  { collectionName: TEAMS_COLLECTIONS.messages, key: "messages" },
  { collectionName: TEAMS_COLLECTIONS.feedback, key: "feedback" },
  { collectionName: TEAMS_COLLECTIONS.weeklyReports, key: "weeklyReports" },
  { collectionName: TEAMS_COLLECTIONS.showcases, key: "showcases" }
];

const MENTOR_PRIVATE_SUBSCRIPTIONS: readonly TeamWorkspaceSubscription[] = [
  { collectionName: TEAMS_COLLECTIONS.resources, key: "resources" },
  { collectionName: TEAMS_COLLECTIONS.comments, key: "comments" },
  { collectionName: TEAMS_COLLECTIONS.finances, key: "finances" },
  { collectionName: TEAMS_COLLECTIONS.dossiers, key: "dossiers" },
  { collectionName: TEAMS_COLLECTIONS.activity, key: "activity" }
];

export function workspaceSubscriptionPlan(role: TeamMember["role"]) {
  return {
    subscriptions: role === "mentor"
      ? MENTOR_VISIBLE_SUBSCRIPTIONS
      : [...MENTOR_VISIBLE_SUBSCRIPTIONS, ...MENTOR_PRIVATE_SUBSCRIPTIONS],
    emptySlices: role === "mentor"
      ? MENTOR_PRIVATE_SUBSCRIPTIONS.map(({ key }) => key)
      : []
  };
}

export function shouldSeedStarterWorkspace(role: TeamMember["role"] | null) {
  return role === "owner" || role === "admin";
}

function nowIso() {
  return new Date().toISOString();
}

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(36).slice(2, 9)}`;
}

function slugify(value: string) {
  return value
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "")
    .slice(0, 54) || "student-project";
}

/**
 * Firestore callable functions use Timestamp values while the Teams domain
 * intentionally uses ISO strings. Normalising at the repository boundary keeps
 * all components independent from the Firebase SDK.
 */
function normaliseFirestoreValue(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(normaliseFirestoreValue);
  if (value instanceof Date) return value.toISOString();
  if (value && typeof value === "object") {
    const timestamp = value as { toDate?: () => Date };
    if (typeof timestamp.toDate === "function") return timestamp.toDate().toISOString();
    return Object.fromEntries(
      Object.entries(value).map(([key, item]) => [key, normaliseFirestoreValue(item)])
    );
  }
  return value;
}

function fromDocument<T>(snapshot: QueryDocumentSnapshot<DocumentData>): T {
  return normaliseFirestoreValue({ id: snapshot.id, ...snapshot.data() }) as T;
}

function cleanForFirestore(value: unknown): unknown {
  if (Array.isArray(value)) {
    return value.map(cleanForFirestore).filter((item) => item !== undefined);
  }
  if (value && typeof value === "object") {
    return Object.fromEntries(
      Object.entries(value)
        .filter(([, item]) => item !== undefined)
        .map(([key, item]) => [key, cleanForFirestore(item)])
    );
  }
  return value;
}

function firestoreData(value: object): DocumentData {
  return cleanForFirestore(value) as DocumentData;
}

function createdAtValue(value: unknown) {
  return typeof value === "string" ? value : "";
}

function newestFirst<T extends { createdAt?: string }>(items: T[]) {
  return [...items].sort((left, right) =>
    createdAtValue(right.createdAt).localeCompare(createdAtValue(left.createdAt))
  );
}

function newestBy<T>(items: T[], value: (item: T) => string | undefined) {
  return [...items].sort((left, right) =>
    createdAtValue(value(right)).localeCompare(createdAtValue(value(left)))
  );
}

export function deriveWorkspaceActivity(
  team: Pick<TeamSpace, "id" | "ownerId">,
  data: Pick<
    WorkspaceSlices,
    "tasks" | "conversations" | "messages" | "finances" | "feedback" | "weeklyReports" | "showcases"
  >
) {
  const conversations = new Map(data.conversations.map((item) => [item.id, item]));
  const events: ActivityEvent[] = [
    ...data.tasks.map((task) => ({
      id: `derived-task-${task.id}`,
      teamId: team.id,
      actorId: task.ownerId ?? team.ownerId,
      kind: "task" as const,
      text: `has “${task.title}” in ${task.status.replace("-", " ")}`,
      createdAt: task.updatedAt || task.createdAt
    })),
    ...data.messages.map((message) => ({
      id: `derived-message-${message.id}`,
      teamId: team.id,
      actorId: message.authorId,
      kind: "message" as const,
      text: `posted in #${conversations.get(message.conversationId)?.name ?? "team"}`,
      createdAt: message.createdAt
    })),
    ...data.finances.map((entry) => ({
      id: `derived-finance-${entry.id}`,
      teamId: team.id,
      actorId: entry.paidBy,
      kind: "finance" as const,
      text: `recorded ₹${entry.amount.toLocaleString("en-IN")} for ${entry.title}`,
      createdAt: entry.createdAt
    })),
    ...data.feedback.map((item) => ({
      id: `derived-feedback-${item.id}`,
      teamId: team.id,
      actorId: item.mentorId,
      kind: "feedback" as const,
      text: `added feedback on “${item.topic}”`,
      createdAt: item.createdAt
    })),
    ...data.weeklyReports.map((report) => ({
      id: `derived-report-${report.id}`,
      teamId: team.id,
      actorId: team.ownerId,
      kind: "report" as const,
      text: "generated a weekly progress report",
      createdAt: report.createdAt
    })),
    ...data.showcases
      .filter((showcase) => showcase.published && showcase.publishedAt)
      .map((showcase) => ({
        id: `derived-showcase-${showcase.slug}`,
        teamId: team.id,
        actorId: team.ownerId,
        kind: "showcase" as const,
        text: "published the project showcase",
        createdAt: showcase.publishedAt!
      }))
  ];

  return newestFirst(events).slice(0, 12);
}

function defaultDossier(projectId: string): ProjectDossier {
  return {
    projectId,
    problem: "",
    solution: "",
    implementation: "",
    impact: "",
    technologies: [],
    updatedAt: nowIso()
  };
}

function defaultShowcase(project: Project, teamId: string): StoredShowcase {
  return {
    teamId,
    projectId: project.id,
    slug: `${slugify(project.name)}-${project.id.slice(-6).toLowerCase()}`,
    published: false,
    headline: project.name,
    description: project.summary,
    highlights: [],
    updatedAt: nowIso()
  };
}

export function createProjectArtifacts(project: Project, teamId: string) {
  return {
    dossier: defaultDossier(project.id),
    showcase: defaultShowcase(project, teamId) as ProjectShowcase
  };
}

export function createPublicShowcaseProjection(
  team: TeamSpace,
  project: Project,
  dossier: ProjectDossier,
  showcase: ProjectShowcase
): PublicShowcaseProjection {
  return {
    teamId: team.id,
    projectId: project.id,
    slug: showcase.slug,
    published: showcase.published,
    headline: showcase.headline,
    description: showcase.description,
    highlights: showcase.highlights,
    repositoryUrl: showcase.repositoryUrl,
    demoUrl: showcase.demoUrl,
    publishedAt: showcase.publishedAt,
    updatedAt: nowIso(),
    project: {
      name: project.name,
      summary: project.summary,
      status: project.status,
      deadline: project.deadline,
      progress: project.progress,
      milestones: project.milestones
    },
    dossier: {
      problem: dossier.problem,
      solution: dossier.solution,
      implementation: dossier.implementation,
      impact: dossier.impact,
      technologies: dossier.technologies,
      updatedAt: dossier.updatedAt
    },
    team: {
      name: team.name,
      category: team.category,
      members: team.members.map((member) => ({
        displayName: member.displayName,
        responsibility: member.responsibility,
        avatarUrl: member.avatarUrl
      }))
    }
  };
}

function starterProject(teamId: string): Project {
  const start = new Date();
  const deadline = new Date(start);
  deadline.setDate(deadline.getDate() + 30);
  return {
    id: `starter-project-${teamId}`,
    teamId,
    name: "First team project",
    summary: "Plan the outcome, assign the first tasks and keep every team decision connected.",
    status: "planning",
    startDate: start.toISOString().slice(0, 10),
    deadline: deadline.toISOString().slice(0, 10),
    progress: 0,
    milestones: [],
    tasks: []
  };
}

async function seedStarterWorkspace(teamId: string, user: WorkspaceIdentity) {
  const { db } = getFirebaseServices();
  const existingProjects = await getDocs(
    query(collection(db, TEAMS_COLLECTIONS.projects), where("teamId", "==", teamId), limit(1))
  );
  if (!existingProjects.empty) return;

  const [teamSnapshot, memberSnapshots] = await Promise.all([
    getDoc(doc(db, TEAMS_COLLECTIONS.teams, teamId)),
    getDocs(collection(db, TEAMS_COLLECTIONS.teams, teamId, "members"))
  ]);
  if (!teamSnapshot.exists()) throw new Error("The new Teams workspace could not be found.");
  const team = normaliseFirestoreValue({
    id: teamSnapshot.id,
    ...teamSnapshot.data(),
    members: memberSnapshots.docs.map((member) => ({
      id: member.id,
      ...member.data(),
      ...(member.id === user.uid ? {
        displayName: user.displayName,
        email: user.email
      } : {})
    }))
  }) as TeamSpace;
  const project = starterProject(teamId);
  const dossier = defaultDossier(project.id);
  const showcase = defaultShowcase(project, teamId);
  const meetingDate = new Date();
  meetingDate.setDate(meetingDate.getDate() + 1);
  meetingDate.setHours(17, 0, 0, 0);
  const meeting: Meeting = {
    id: `starter-meeting-${teamId}`,
    teamId,
    projectId: project.id,
    title: "Team kickoff",
    agenda: ["Define the project outcome", "Assign responsibilities", "Agree on the next milestone"],
    notes: "",
    scheduledAt: meetingDate.toISOString(),
    durationMinutes: 45,
    status: "scheduled",
    attendeeIds: [user.uid],
    decisions: [],
    actionItems: []
  };
  const conversation: Conversation = {
    id: `general-${teamId}`,
    teamId,
    kind: CHANNEL_CONVERSATION_KIND,
    name: "general",
    description: "Announcements and team-wide coordination",
    participantIds: [user.uid],
    unreadCount: 0
  };
  const createdAt = nowIso();
  const batch = writeBatch(db);
  batch.set(doc(db, TEAMS_COLLECTIONS.projects, project.id), firestoreData({
    ...project,
    tasks: undefined,
    createdAt
  }));
  batch.set(doc(db, TEAMS_COLLECTIONS.meetings, meeting.id), firestoreData(meeting));
  batch.set(doc(db, TEAMS_COLLECTIONS.conversations, conversation.id), firestoreData(conversation));
  batch.set(doc(db, TEAMS_COLLECTIONS.dossiers, project.id), firestoreData({
    ...dossier,
    teamId
  } satisfies StoredDossier));
  batch.set(
    doc(db, TEAMS_COLLECTIONS.showcases, showcase.slug),
    firestoreData(createPublicShowcaseProjection(team, project, dossier, showcase))
  );
  await batch.commit();
}

/**
 * Ensures an authenticated account has a Teams-only profile and workspace.
 * Team creation remains server-side so the owner membership and team document
 * are committed atomically under the existing security model.
 */
export async function ensureUserWorkspace(user: WorkspaceIdentity): Promise<string> {
  const { app, db } = getFirebaseServices();
  const profileReference = doc(db, TEAMS_COLLECTIONS.users, user.uid);
  const existingProfile = await getDoc(profileReference);
  const profile = existingProfile.exists()
    ? normaliseFirestoreValue(existingProfile.data()) as StoredUserProfile
    : null;
  const existingTeamId = profile?.activeTeamId || profile?.teamIds?.[0];

  if (existingTeamId) {
    const membershipSnapshot = await getDoc(
      doc(db, TEAMS_COLLECTIONS.teams, existingTeamId, "members", user.uid)
    );
    const membershipRole = membershipSnapshot.exists()
      ? String(membershipSnapshot.data().role) as TeamMember["role"]
      : null;
    await setDoc(profileReference, firestoreData({
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      avatarUrl: user.photoURL,
      activeTeamId: existingTeamId,
      teamIds: Array.from(new Set([...(profile?.teamIds ?? []), existingTeamId]))
    }), { merge: true });
    if (shouldSeedStarterWorkspace(membershipRole)) {
      await seedStarterWorkspace(existingTeamId, user);
    }
    return existingTeamId;
  }

  const createTeam = httpsCallable<
    { name: string; summary: string; category: TeamSpace["category"] },
    { teamId: string }
  >(getFunctions(app, FUNCTIONS_REGION), "teamsCreateTeamSpace");
  const firstName = user.displayName.trim().split(/\s+/)[0] || "My";
  const result = await createTeam({
    name: `${firstName}'s Team`,
    summary: "A shared workspace for our student team to plan, build, report and present.",
    category: "college-project"
  });
  const teamId = result.data.teamId;

  await setDoc(profileReference, firestoreData({
    uid: user.uid,
    displayName: user.displayName,
    email: user.email,
    avatarUrl: user.photoURL,
    title: "Team lead · Project owner",
    timezone: Intl.DateTimeFormat().resolvedOptions().timeZone || "Asia/Kolkata",
    activeTeamId: teamId,
    teamIds: [teamId]
  }), { merge: true });
  await seedStarterWorkspace(teamId, user);
  return teamId;
}

function subscribeToQuery<T>(
  source: Query<DocumentData>,
  onValue: (items: T[]) => void,
  onError: (error: Error) => void
) {
  return onSnapshot(source, (snapshot) => {
    onValue(snapshot.docs.map((item) => fromDocument<T>(item)));
  }, (error) => onError(error));
}

/**
 * Subscribes to the complete active workspace. Every query includes either the
 * active Teams teamId or the signed-in uid, preventing accidental reads from
 * any non-Teams collection or another team.
 */
export function subscribeToWorkspace(
  teamId: string,
  user: WorkspaceIdentity,
  onValue: (snapshot: TeamsSnapshot) => void,
  onError: (error: Error) => void
): Unsubscribe {
  const { db } = getFirebaseServices();
  const slices: WorkspaceSlices = {
    profile: null,
    team: null,
    members: [],
    invitations: [],
    projects: [],
    tasks: [],
    meetings: [],
    resources: [],
    comments: [],
    conversations: [],
    messages: [],
    notifications: [],
    finances: [],
    feedback: [],
    weeklyReports: [],
    dossiers: [],
    showcases: [],
    activity: []
  };
  const ready = new Set<keyof WorkspaceSlices>();
  const unsubscribers: Unsubscribe[] = [];
  let workspaceCollectionsSubscribed = false;

  const emit = () => {
    if (!WORKSPACE_SLICE_KEYS.every((key) => ready.has(key)) || !slices.team) return;
    const projects = newestFirst(slices.projects).map((project) => ({
      ...project,
      milestones: project.milestones ?? [],
      tasks: slices.tasks.filter((task) => task.projectId === project.id)
    }));
    const profile = slices.profile;
    const membership = slices.members.find((member) => member.uid === user.uid);
    const activity = membership?.role === "mentor"
      ? []
      : newestFirst([
          ...slices.activity,
          ...deriveWorkspaceActivity(slices.team, slices)
        ]).slice(0, 12);
    const currentUser: TeamsUserProfile = {
      uid: user.uid,
      displayName: profile?.displayName || user.displayName,
      email: profile?.email || user.email,
      avatarUrl: profile?.avatarUrl || user.photoURL,
      title: profile?.title || "Student team member",
      timezone: profile?.timezone || "Asia/Kolkata",
      createdAt: profile?.createdAt || nowIso()
    };

    onValue({
      currentUser,
      activeTeamId: teamId,
      teams: [{
        ...slices.team,
        members: slices.members.map((member) =>
          member.uid === user.uid
            ? { ...member, displayName: user.displayName, email: user.email }
            : member
        )
      }],
      invitations: newestFirst(slices.invitations),
      projects,
      meetings: newestBy(slices.meetings, (meeting) => meeting.scheduledAt),
      resources: newestFirst(slices.resources),
      comments: newestFirst(slices.comments),
      conversations: newestBy(slices.conversations, (conversation) => conversation.lastMessageAt),
      messages: newestFirst(slices.messages).reverse(),
      notifications: newestFirst(slices.notifications),
      finances: newestFirst(slices.finances),
      feedback: newestFirst(slices.feedback),
      weeklyReports: newestFirst(slices.weeklyReports),
      dossiers: slices.dossiers,
      showcases: slices.showcases,
      activity
    });
  };

  const setSlice = <K extends keyof WorkspaceSlices>(key: K, value: WorkspaceSlices[K]) => {
    slices[key] = value;
    ready.add(key);
    emit();
  };
  const fail = (caught: Error) => onError(caught);

  const teamQuery = (
    collectionName: (typeof TEAMS_COLLECTIONS)[keyof typeof TEAMS_COLLECTIONS],
    key: TeamWorkspaceSliceKey,
    constraints: readonly QueryConstraint[] = []
  ) => {
    unsubscribers.push(subscribeToQuery<unknown>(
      query(collection(db, collectionName), where("teamId", "==", teamId), ...constraints),
      (items) => setSlice(key, items as WorkspaceSlices[typeof key]),
      fail
    ));
  };

  const subscribeForRole = (role: TeamMember["role"]) => {
    if (workspaceCollectionsSubscribed) return;
    workspaceCollectionsSubscribed = true;

    const invitationQuery = role === "owner" || role === "admin"
      ? query(collection(db, TEAMS_COLLECTIONS.invitations), where("teamId", "==", teamId))
      : query(
          collection(db, TEAMS_COLLECTIONS.invitations),
          where("email", "==", user.email.trim().toLowerCase())
        );
    unsubscribers.push(subscribeToQuery<TeamInvitation>(
      invitationQuery,
      (invitations) => setSlice(
        "invitations",
        invitations.filter((invitation) => invitation.teamId === teamId)
      ),
      fail
    ));

    const plan = workspaceSubscriptionPlan(role);
    for (const subscription of plan.subscriptions) {
      teamQuery(subscription.collectionName, subscription.key, subscription.constraints);
    }
    // Mentor documents deliberately omit private execution, finance and
    // internal documentation slices. Marking them ready avoids opening
    // listeners the security rules must reject and lets the portal hydrate.
    for (const key of plan.emptySlices) setSlice(key, []);
  };

  unsubscribers.push(onSnapshot(doc(db, TEAMS_COLLECTIONS.users, user.uid), (snapshot) => {
    setSlice(
      "profile",
      snapshot.exists()
        ? normaliseFirestoreValue({ uid: snapshot.id, ...snapshot.data() }) as StoredUserProfile
        : null
    );
  }, fail));
  unsubscribers.push(onSnapshot(doc(db, TEAMS_COLLECTIONS.teams, teamId), (snapshot) => {
    setSlice(
      "team",
      snapshot.exists()
        ? normaliseFirestoreValue({ id: snapshot.id, ...snapshot.data(), members: [] }) as TeamSpace
        : null
    );
  }, fail));
  unsubscribers.push(subscribeToQuery<TeamMember>(
    collection(db, TEAMS_COLLECTIONS.teams, teamId, "members"),
    (items) => {
      setSlice("members", items);
      const membership = items.find((member) => member.uid === user.uid);
      if (membership) subscribeForRole(membership.role);
    },
    fail
  ));
  unsubscribers.push(subscribeToQuery<TeamsNotification>(
    query(collection(db, TEAMS_COLLECTIONS.notifications), where("uid", "==", user.uid)),
    (items) => setSlice("notifications", items),
    fail
  ));

  return () => unsubscribers.forEach((unsubscribe) => unsubscribe());
}

export async function createTeamInvitation(
  teamId: string,
  input: Pick<TeamInvitation, "email" | "role" | "responsibility">
) {
  const { app } = getFirebaseServices();
  const callable = httpsCallable<
    typeof input & { teamId: string },
    { invitationId: string; token: string }
  >(getFunctions(app, FUNCTIONS_REGION), "teamsCreateTeamInvitation");
  return (await callable({ teamId, ...input })).data;
}

export async function acceptTeamInvitation(invitationId: string, token: string) {
  const { app, auth } = getFirebaseServices();
  if (!auth.currentUser) throw new Error("Sign in with the invited email before accepting this invitation.");
  const callable = httpsCallable<
    { invitationId: string; token: string },
    { accepted: boolean; teamId: string }
  >(getFunctions(app, FUNCTIONS_REGION), "teamsAcceptTeamInvitation");
  return (await callable({ invitationId, token })).data;
}

export async function saveProject(team: TeamSpace, project: Project) {
  const { db } = getFirebaseServices();
  const { dossier, showcase } = createProjectArtifacts(project, team.id);
  const batch = writeBatch(db);
  batch.set(doc(db, TEAMS_COLLECTIONS.projects, project.id), firestoreData({
    ...project,
    tasks: undefined,
    createdAt: nowIso()
  }));
  batch.set(doc(db, TEAMS_COLLECTIONS.dossiers, project.id), firestoreData({
    ...dossier,
    teamId: team.id
  } satisfies StoredDossier));
  batch.set(
    doc(db, TEAMS_COLLECTIONS.showcases, showcase.slug),
    firestoreData(createPublicShowcaseProjection(team, project, dossier, showcase))
  );
  await batch.commit();
  return { dossier, showcase };
}

export async function saveTask(teamId: string, task: TeamTask) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.tasks, task.id), firestoreData({ ...task, teamId }));
}

export async function updateTask(taskId: string, input: Partial<TeamTask>) {
  const { db } = getFirebaseServices();
  await updateDoc(doc(db, TEAMS_COLLECTIONS.tasks, taskId), firestoreData(input));
}

export async function saveMeeting(meeting: Meeting) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.meetings, meeting.id), firestoreData(meeting));
}

export async function saveResource(resource: ResourceItem) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.resources, resource.id), firestoreData(resource));
}

export async function saveMessage(teamId: string, message: ChatMessage) {
  const { db } = getFirebaseServices();
  await setDoc(
    doc(db, TEAMS_COLLECTIONS.messages, message.id),
    firestoreData({ ...message, teamId } satisfies StoredMessage)
  );
}

export async function updateConversation(conversationId: string, input: Partial<Conversation>) {
  const { db } = getFirebaseServices();
  await updateDoc(doc(db, TEAMS_COLLECTIONS.conversations, conversationId), firestoreData(input));
}

export async function saveFinance(finance: FinanceEntry) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.finances, finance.id), firestoreData(finance));
}

export async function updateFinance(financeId: string, input: Partial<FinanceEntry>) {
  const { db } = getFirebaseServices();
  await updateDoc(doc(db, TEAMS_COLLECTIONS.finances, financeId), firestoreData(input));
}

export async function saveFeedback(feedback: MentorFeedback) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.feedback, feedback.id), firestoreData(feedback));
}

export async function updateFeedback(feedbackId: string, input: Partial<MentorFeedback>) {
  const { db } = getFirebaseServices();
  await updateDoc(doc(db, TEAMS_COLLECTIONS.feedback, feedbackId), firestoreData(input));
}

export async function saveWeeklyReport(report: WeeklyReport) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.weeklyReports, report.id), firestoreData(report));
}

export async function saveDossier(
  team: TeamSpace,
  project: Project,
  dossier: ProjectDossier,
  showcase?: ProjectShowcase
) {
  const { db } = getFirebaseServices();
  const batch = writeBatch(db);
  batch.set(doc(db, TEAMS_COLLECTIONS.dossiers, project.id), firestoreData({
    ...dossier,
    teamId: team.id
  } satisfies StoredDossier));
  if (showcase) {
    batch.set(
      doc(db, TEAMS_COLLECTIONS.showcases, showcase.slug),
      firestoreData(createPublicShowcaseProjection(team, project, dossier, showcase))
    );
  }
  await batch.commit();
}

export async function saveShowcase(
  team: TeamSpace,
  project: Project,
  dossier: ProjectDossier,
  showcase: ProjectShowcase
) {
  const { db } = getFirebaseServices();
  await setDoc(
    doc(db, TEAMS_COLLECTIONS.showcases, showcase.slug),
    firestoreData(createPublicShowcaseProjection(team, project, dossier, showcase))
  );
}

export async function saveTeamProfile(
  team: TeamSpace,
  projects: Project[],
  dossiers: ProjectDossier[],
  showcases: ProjectShowcase[]
) {
  const { db } = getFirebaseServices();
  const batch = writeBatch(db);
  batch.update(doc(db, TEAMS_COLLECTIONS.teams, team.id), firestoreData({
    name: team.name,
    summary: team.summary,
    category: team.category
  }));
  for (const showcase of showcases) {
    const project = projects.find((item) => item.id === showcase.projectId);
    const dossier = dossiers.find((item) => item.projectId === showcase.projectId);
    if (!project || !dossier) continue;
    batch.set(
      doc(db, TEAMS_COLLECTIONS.showcases, showcase.slug),
      firestoreData(createPublicShowcaseProjection(team, project, dossier, showcase))
    );
  }
  await batch.commit();
}

export async function markUserNotificationsRead(uid: string) {
  const { db } = getFirebaseServices();
  const notifications = await getDocs(
    query(collection(db, TEAMS_COLLECTIONS.notifications), where("uid", "==", uid))
  );
  if (notifications.empty) return;
  const batch = writeBatch(db);
  for (const notification of notifications.docs) {
    batch.update(notification.ref, { read: true });
  }
  await batch.commit();
}

export function subscribeToPublicShowcase(
  slug: string,
  onValue: (showcase: PublicShowcaseProjection | null) => void,
  onError: (error: Error) => void
) {
  const { db } = getFirebaseServices();
  return onSnapshot(doc(db, TEAMS_COLLECTIONS.showcases, slug), (snapshot) => {
    if (!snapshot.exists()) {
      onValue(null);
      return;
    }
    const value = normaliseFirestoreValue(snapshot.data()) as PublicShowcaseProjection;
    onValue(value.published ? value : null);
  }, (caught) => {
    // An unpublished document and an unknown slug should look identical to an
    // anonymous visitor; never leak whether a private showcase exists.
    if ((caught as { code?: string }).code === "permission-denied") {
      onValue(null);
      return;
    }
    onError(caught);
  });
}

// Kept as small public helpers for scripts and incremental migrations.
export async function loadTeam(teamId: string): Promise<TeamSpace | null> {
  const { db } = getFirebaseServices();
  const snapshot = await getDoc(doc(db, TEAMS_COLLECTIONS.teams, teamId));
  return snapshot.exists()
    ? normaliseFirestoreValue({ id: snapshot.id, ...snapshot.data(), members: [] }) as TeamSpace
    : null;
}

export async function loadProjects(teamId: string): Promise<Project[]> {
  const { db } = getFirebaseServices();
  const snapshot = await getDocs(
    query(collection(db, TEAMS_COLLECTIONS.projects), where("teamId", "==", teamId))
  );
  return snapshot.docs.map((item) => fromDocument<Project>(item));
}

export async function createTeamTask(teamId: string, task: Omit<TeamTask, "id">) {
  const id = makeId("task");
  await saveTask(teamId, { id, ...task });
  return id;
}

export async function updateMemberPresence(teamId: string, uid: string, presence: string) {
  const { db } = getFirebaseServices();
  await setDoc(doc(db, TEAMS_COLLECTIONS.teams, teamId, "members", uid), {
    presence,
    lastSeenAt: nowIso()
  }, { merge: true });
}
