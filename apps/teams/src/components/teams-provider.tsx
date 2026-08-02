"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode
} from "react";
import { demoSnapshot } from "@/data/demo";
import type {
  ActivityEvent,
  ChatMessage,
  FinanceEntry,
  Meeting,
  MentorFeedback,
  Project,
  ProjectDossier,
  ProjectShowcase,
  ResourceItem,
  TeamInvitation,
  TeamRole,
  TeamSpace,
  TeamTask,
  TeamsSnapshot,
  WeeklyReport
} from "@/domain/models";
import {
  createProjectArtifacts,
  createTeamInvitation,
  ensureUserWorkspace,
  markUserNotificationsRead,
  saveDossier,
  saveFeedback,
  saveFinance,
  saveMeeting,
  saveMessage,
  saveProject,
  saveResource,
  saveShowcase,
  saveTask,
  saveTeamProfile,
  saveWeeklyReport,
  subscribeToWorkspace,
  updateConversation,
  updateFeedback,
  updateFinance,
  updateTask
} from "@/lib/firebase/repository";
import { useAuth } from "./auth-provider";

const STORAGE_KEY = "nexora-teams-demo-v2";

type TaskDraft = Pick<TeamTask, "title" | "description" | "priority"> &
  Partial<Pick<TeamTask, "ownerId" | "dueDate" | "milestoneId">>;
type ProjectDraft = Pick<Project, "name" | "summary" | "startDate" | "deadline">;
type MeetingDraft = Pick<Meeting, "title" | "scheduledAt" | "durationMinutes"> & {
  agenda: string[];
};
type ResourceDraft = Pick<ResourceItem, "title" | "description" | "type" | "url" | "category">;
type FinanceDraft = Pick<FinanceEntry, "title" | "amount" | "paidBy" | "participantIds" | "category" | "kind">;
type FeedbackDraft = Pick<MentorFeedback, "topic" | "body" | "priority">;
type TeamDraft = Pick<TeamSpace, "name" | "summary" | "category">;

interface TeamsContextValue {
  state: TeamsSnapshot;
  activeProject: Project;
  demo: boolean;
  loading: boolean;
  error: string | null;
  retry: () => void;
  inviteMember: (input: {
    email: string;
    role: Exclude<TeamRole, "owner">;
    responsibility: string;
  }) => Promise<{ invitationId: string; token: string }>;
  createProject: (input: ProjectDraft) => void;
  createTask: (input: TaskDraft) => void;
  moveTask: (taskId: string, status: TeamTask["status"]) => void;
  createMeeting: (input: MeetingDraft) => void;
  createResource: (input: ResourceDraft) => void;
  sendMessage: (conversationId: string, body: string) => void;
  markConversationRead: (conversationId: string) => void;
  addFinance: (input: FinanceDraft) => void;
  settleFinance: (financeId: string) => void;
  addFeedback: (input: FeedbackDraft) => void;
  resolveFeedback: (feedbackId: string) => void;
  generateWeeklyReport: () => void;
  updateDossier: (input: Partial<Omit<ProjectDossier, "projectId" | "updatedAt">>) => void;
  updateShowcase: (input: Partial<Omit<ProjectShowcase, "projectId">>) => void;
  updateTeam: (input: TeamDraft) => void;
  markNotificationsRead: () => void;
  resetDemo: () => void;
}

const TeamsContext = createContext<TeamsContextValue | null>(null);

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
}

export function TeamsProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [state, setState] = useState<TeamsSnapshot>(demoSnapshot);
  const [hydrated, setHydrated] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [retryVersion, setRetryVersion] = useState(0);
  const demo = !user || user.demo;

  useEffect(() => {
    if (!demo || !user) return;
    let nextState = demoSnapshot;
    const stored = window.localStorage.getItem(STORAGE_KEY);
    if (stored) {
      try {
        nextState = { ...demoSnapshot, ...(JSON.parse(stored) as Partial<TeamsSnapshot>) };
      } catch {
        window.localStorage.removeItem(STORAGE_KEY);
      }
    }
    const memberId = nextState.currentUser.uid;
    nextState = {
      ...nextState,
      currentUser: {
        ...nextState.currentUser,
        displayName: user.displayName,
        email: user.email
      },
      teams: nextState.teams.map((team) => ({
        ...team,
        members: team.members.map((member) =>
          member.uid === memberId
            ? { ...member, displayName: user.displayName, email: user.email }
            : member
        )
      }))
    };
    // Hydrate the demo repository once from its external browser store.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setState(nextState);
    setHydrated(true);
    setLoading(false);
    setError(null);
  }, [demo, user]);

  useEffect(() => {
    if (demo && hydrated) window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  }, [demo, hydrated, state]);

  useEffect(() => {
    if (demo || !user) return;
    let cancelled = false;
    let unsubscribe: (() => void) | undefined;

    ensureUserWorkspace(user)
      .then((teamId) => {
        if (cancelled) return;
        unsubscribe = subscribeToWorkspace(teamId, user, (snapshot) => {
          if (cancelled) return;
          setState(snapshot);
          setHydrated(true);
          setLoading(false);
          setError(null);
        }, (caught) => {
          if (cancelled) return;
          setError(caught.message || "The team workspace could not be synchronised.");
          setLoading(false);
        });
      })
      .catch((caught: unknown) => {
        if (cancelled) return;
        setError(caught instanceof Error ? caught.message : "The team workspace could not be opened.");
        setLoading(false);
      });

    return () => {
      cancelled = true;
      unsubscribe?.();
    };
  }, [demo, retryVersion, user]);

  const retry = useCallback(() => {
    setLoading(true);
    setHydrated(false);
    setError(null);
    setRetryVersion((current) => current + 1);
  }, []);

  const persist = useCallback((operation: () => Promise<unknown>) => {
    if (demo) return;
    void operation().catch((caught: unknown) => {
      setError(caught instanceof Error ? caught.message : "The latest workspace change could not be saved.");
    });
  }, [demo]);

  const activeProject = state.projects.find((project) => project.teamId === state.activeTeamId)
    ?? state.projects[0];
  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId)
    ?? state.teams[0];

  const inviteMember = useCallback<TeamsContextValue["inviteMember"]>(async (input) => {
    const invitation: TeamInvitation = {
      id: makeId("invite"),
      teamId: state.activeTeamId,
      ...input,
      status: "pending",
      invitedBy: state.currentUser.uid,
      createdAt: new Date().toISOString(),
      expiresAt: new Date(Date.now() + 7 * 86_400_000).toISOString()
    };
    setState((current) => ({ ...current, invitations: [invitation, ...current.invitations] }));
    if (demo) {
      return {
        invitationId: invitation.id,
        token: `${activeTeam.inviteCode}-${invitation.id}`
      };
    }
    try {
      return await createTeamInvitation(state.activeTeamId, input);
    } catch (caught) {
      const message = caught instanceof Error ? caught.message : "The teammate invitation could not be created.";
      setError(message);
      throw caught;
    }
  }, [activeTeam.inviteCode, demo, state.activeTeamId, state.currentUser.uid]);

  const createProject = useCallback<TeamsContextValue["createProject"]>((input) => {
    const project: Project = {
      id: makeId("project"),
      teamId: state.activeTeamId,
      ...input,
      status: "planning",
      progress: 0,
      milestones: [],
      tasks: []
    };
    const { dossier, showcase } = createProjectArtifacts(project, state.activeTeamId);
    setState((current) => ({
      ...current,
      projects: [project, ...current.projects],
      dossiers: [dossier, ...current.dossiers],
      showcases: [showcase, ...current.showcases]
    }));
    persist(() => saveProject(activeTeam, project));
  }, [activeTeam, persist, state.activeTeamId]);

  const createTask = useCallback<TeamsContextValue["createTask"]>((input) => {
    const task: TeamTask = {
      id: makeId("task"),
      projectId: activeProject.id,
      title: input.title,
      description: input.description,
      priority: input.priority,
      ownerId: input.ownerId,
      dueDate: input.dueDate,
      milestoneId: input.milestoneId,
      status: "backlog",
      labels: [],
      commentCount: 0,
      attachmentCount: 0,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
    setState((current) => ({
      ...current,
      projects: current.projects.map((project) =>
        project.id === activeProject.id ? { ...project, tasks: [...project.tasks, task] } : project
      )
    }));
    persist(() => saveTask(state.activeTeamId, task));
  }, [activeProject.id, persist, state.activeTeamId]);

  const moveTask = useCallback<TeamsContextValue["moveTask"]>((taskId, status) => {
    const updatedAt = new Date().toISOString();
    setState((current) => ({
      ...current,
      projects: current.projects.map((project) => ({
        ...project,
        tasks: project.tasks.map((task) =>
          task.id === taskId ? { ...task, status, updatedAt } : task
        )
      }))
    }));
    persist(() => updateTask(taskId, { status, updatedAt }));
  }, [persist]);

  const createMeeting = useCallback<TeamsContextValue["createMeeting"]>((input) => {
    const meeting: Meeting = {
      id: makeId("meeting"),
      teamId: state.activeTeamId,
      projectId: activeProject.id,
      ...input,
      notes: "",
      status: "scheduled",
      attendeeIds: [],
      decisions: [],
      actionItems: []
    };
    setState((current) => ({ ...current, meetings: [meeting, ...current.meetings] }));
    persist(() => saveMeeting(meeting));
  }, [activeProject.id, persist, state.activeTeamId]);

  const createResource = useCallback<TeamsContextValue["createResource"]>((input) => {
    const resource: ResourceItem = {
      id: makeId("resource"),
      teamId: state.activeTeamId,
      projectId: activeProject.id,
      ownerId: state.currentUser.uid,
      createdAt: new Date().toISOString(),
      ...input
    };
    setState((current) => ({ ...current, resources: [resource, ...current.resources] }));
    persist(() => saveResource(resource));
  }, [activeProject.id, persist, state.activeTeamId, state.currentUser.uid]);

  const sendMessage = useCallback<TeamsContextValue["sendMessage"]>((conversationId, body) => {
    const message: ChatMessage = {
      id: makeId("message"),
      conversationId,
      authorId: state.currentUser.uid,
      body,
      createdAt: new Date().toISOString(),
      reactions: {}
    };
    setState((current) => ({
      ...current,
      messages: [...current.messages, message],
      conversations: current.conversations.map((conversation) =>
        conversation.id === conversationId
          ? { ...conversation, lastMessageAt: message.createdAt, unreadCount: 0 }
          : conversation
      )
    }));
    persist(() => Promise.all([
      saveMessage(state.activeTeamId, message),
      updateConversation(conversationId, { lastMessageAt: message.createdAt, unreadCount: 0 })
    ]));
  }, [persist, state.activeTeamId, state.currentUser.uid]);

  const markConversationRead = useCallback<TeamsContextValue["markConversationRead"]>((conversationId) => {
    setState((current) => ({
      ...current,
      conversations: current.conversations.map((conversation) =>
        conversation.id === conversationId ? { ...conversation, unreadCount: 0 } : conversation
      )
    }));
    persist(() => updateConversation(conversationId, { unreadCount: 0 }));
  }, [persist]);

  const addFinance = useCallback<TeamsContextValue["addFinance"]>((input) => {
    const createdAt = new Date().toISOString();
    const finance: FinanceEntry = {
      id: makeId("finance"),
      teamId: state.activeTeamId,
      projectId: activeProject.id,
      status: input.kind === "contribution" ? "settled" : "open",
      createdAt,
      ...input
    };
    const activity: ActivityEvent = {
      id: makeId("activity"),
      teamId: state.activeTeamId,
      actorId: state.currentUser.uid,
      kind: "finance",
      text: `recorded ₹${input.amount.toLocaleString("en-IN")} for ${input.title}`,
      createdAt
    };
    setState((current) => ({
      ...current,
      finances: [finance, ...current.finances],
      activity: [activity, ...current.activity]
    }));
    persist(() => saveFinance(finance));
  }, [activeProject.id, persist, state.activeTeamId, state.currentUser.uid]);

  const settleFinance = useCallback<TeamsContextValue["settleFinance"]>((financeId) => {
    const settledAt = new Date().toISOString();
    setState((current) => ({
      ...current,
      finances: current.finances.map((finance) =>
        finance.id === financeId
          ? { ...finance, status: "settled", settledAt }
          : finance
      )
    }));
    persist(() => updateFinance(financeId, { status: "settled", settledAt }));
  }, [persist]);

  const addFeedback = useCallback<TeamsContextValue["addFeedback"]>((input) => {
    const createdAt = new Date().toISOString();
    const feedback: MentorFeedback = {
      id: makeId("feedback"),
      teamId: state.activeTeamId,
      projectId: activeProject.id,
      mentorId: state.currentUser.uid,
      status: "open",
      createdAt,
      ...input
    };
    setState((current) => ({
      ...current,
      feedback: [feedback, ...current.feedback],
      activity: [{
        id: makeId("activity"),
        teamId: state.activeTeamId,
        actorId: state.currentUser.uid,
        kind: "feedback",
        text: `added mentor feedback on “${input.topic}”`,
        createdAt
      }, ...current.activity]
    }));
    persist(() => saveFeedback(feedback));
  }, [activeProject.id, persist, state.activeTeamId, state.currentUser.uid]);

  const resolveFeedback = useCallback<TeamsContextValue["resolveFeedback"]>((feedbackId) => {
    const resolvedAt = new Date().toISOString();
    setState((current) => ({
      ...current,
      feedback: current.feedback.map((item) =>
        item.id === feedbackId
          ? { ...item, status: "resolved", resolvedAt }
          : item
      )
    }));
    persist(() => updateFeedback(feedbackId, { status: "resolved", resolvedAt }));
  }, [persist]);

  const generateWeeklyReport = useCallback(() => {
    const done = activeProject.tasks.filter((task) => task.status === "done");
    const active = activeProject.tasks.filter((task) => task.status !== "done");
    const urgent = active.filter((task) => task.priority === "urgent");
    const now = new Date();
    const weekStart = new Date(now);
    weekStart.setDate(now.getDate() - 6);
    const report: WeeklyReport = {
      id: makeId("report"),
      teamId: state.activeTeamId,
      projectId: activeProject.id,
      weekStart: weekStart.toISOString().slice(0, 10),
      weekEnd: now.toISOString().slice(0, 10),
      summary: `${activeProject.name} is ${activeProject.progress}% complete with ${done.length} finished task${done.length === 1 ? "" : "s"} and ${active.length} still active.`,
      wins: done.length ? done.map((task) => task.title).slice(0, 3) : ["Team workspace and delivery plan updated"],
      blockers: urgent.length ? urgent.map((task) => `${task.title} is urgent`).slice(0, 3) : ["No critical blockers reported"],
      nextSteps: active.slice(0, 3).map((task) => task.title),
      generatedBy: "assistant",
      createdAt: now.toISOString()
    };
    setState((current) => ({
      ...current,
      weeklyReports: [report, ...current.weeklyReports],
      activity: [{
        id: makeId("activity"),
        teamId: state.activeTeamId,
        actorId: state.currentUser.uid,
        kind: "report",
        text: "generated a new weekly progress report",
        createdAt: now.toISOString()
      }, ...current.activity]
    }));
    persist(() => saveWeeklyReport(report));
  }, [activeProject, persist, state.activeTeamId, state.currentUser.uid]);

  const updateDossier = useCallback<TeamsContextValue["updateDossier"]>((input) => {
    const existing = state.dossiers.find((dossier) => dossier.projectId === activeProject.id);
    const dossier: ProjectDossier = {
      projectId: activeProject.id,
      problem: "",
      solution: "",
      implementation: "",
      impact: "",
      technologies: [],
      ...existing,
      ...input,
      updatedAt: new Date().toISOString()
    };
    setState((current) => ({
      ...current,
      dossiers: current.dossiers.some((dossier) => dossier.projectId === activeProject.id)
        ? current.dossiers.map((item) =>
            item.projectId === activeProject.id
              ? dossier
              : item
          )
        : [dossier, ...current.dossiers]
    }));
    const showcase = state.showcases.find((item) => item.projectId === activeProject.id);
    persist(() => saveDossier(activeTeam, activeProject, dossier, showcase));
  }, [activeProject, activeTeam, persist, state.dossiers, state.showcases]);

  const updateShowcase = useCallback<TeamsContextValue["updateShowcase"]>((input) => {
    const now = new Date().toISOString();
    const existing = state.showcases.find((showcase) => showcase.projectId === activeProject.id);
    if (!existing) return;
    const showcase: ProjectShowcase = {
      ...existing,
      ...input,
      publishedAt: input.published === true ? now : existing.publishedAt
    };
    setState((current) => ({
      ...current,
      showcases: current.showcases.map((showcase) =>
        showcase.projectId === activeProject.id
          ? {
              ...showcase,
              ...input,
              publishedAt: input.published === true ? now : showcase.publishedAt
            }
          : showcase
      ),
      activity: input.published === true ? [{
        id: makeId("activity"),
        teamId: state.activeTeamId,
        actorId: state.currentUser.uid,
        kind: "showcase",
        text: "published the public project showcase",
        createdAt: now
      }, ...current.activity] : current.activity
    }));
    const dossier = state.dossiers.find((item) => item.projectId === activeProject.id);
    if (dossier) persist(() => saveShowcase(activeTeam, activeProject, dossier, showcase));
  }, [
    activeProject,
    activeTeam,
    persist,
    state.activeTeamId,
    state.currentUser.uid,
    state.dossiers,
    state.showcases
  ]);

  const updateTeam = useCallback<TeamsContextValue["updateTeam"]>((input) => {
    const team = { ...activeTeam, ...input };
    setState((current) => ({
      ...current,
      teams: current.teams.map((team) =>
        team.id === current.activeTeamId ? { ...team, ...input } : team
      )
    }));
    persist(() => saveTeamProfile(team, state.projects, state.dossiers, state.showcases));
  }, [activeTeam, persist, state.dossiers, state.projects, state.showcases]);

  const markNotificationsRead = useCallback(() => {
    setState((current) => ({
      ...current,
      notifications: current.notifications.map((notification) => ({ ...notification, read: true }))
    }));
    persist(() => markUserNotificationsRead(state.currentUser.uid));
  }, [persist, state.currentUser.uid]);

  const resetDemo = useCallback(() => {
    if (!demo) return;
    window.localStorage.removeItem(STORAGE_KEY);
    if (!user) {
      setState(demoSnapshot);
      return;
    }
    const memberId = demoSnapshot.currentUser.uid;
    setState({
      ...demoSnapshot,
      currentUser: {
        ...demoSnapshot.currentUser,
        displayName: user.displayName,
        email: user.email
      },
      teams: demoSnapshot.teams.map((team) => ({
        ...team,
        members: team.members.map((member) =>
          member.uid === memberId
            ? { ...member, displayName: user.displayName, email: user.email }
            : member
        )
      }))
    });
  }, [demo, user]);

  const value = useMemo(() => ({
    state,
    activeProject,
    demo,
    loading,
    error,
    retry,
    inviteMember,
    createProject,
    createTask,
    moveTask,
    createMeeting,
    createResource,
    sendMessage,
    markConversationRead,
    addFinance,
    settleFinance,
    addFeedback,
    resolveFeedback,
    generateWeeklyReport,
    updateDossier,
    updateShowcase,
    updateTeam,
    markNotificationsRead,
    resetDemo
  }), [
    activeProject,
    addFeedback,
    addFinance,
    createMeeting,
    createProject,
    createResource,
    createTask,
    demo,
    error,
    generateWeeklyReport,
    inviteMember,
    loading,
    markConversationRead,
    markNotificationsRead,
    moveTask,
    resolveFeedback,
    resetDemo,
    retry,
    sendMessage,
    settleFinance,
    state,
    updateDossier,
    updateShowcase,
    updateTeam
  ]);

  if (!demo && loading) {
    return (
      <div className="auth-loading">
        <span className="auth-spinner" />
        <strong>Synchronising your Nexora Teams workspace…</strong>
      </div>
    );
  }

  if (!demo && error && !hydrated) {
    return (
      <div className="auth-loading" role="alert">
        <strong>We could not open your team workspace.</strong>
        <span>{error}</span>
        <button className="button" type="button" onClick={retry}>Try again</button>
      </div>
    );
  }

  return <TeamsContext.Provider value={value}>{children}</TeamsContext.Provider>;
}

export function useTeams() {
  const context = useContext(TeamsContext);
  if (!context) throw new Error("useTeams must be used inside TeamsProvider");
  return context;
}
