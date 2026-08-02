"use client";

import {
  Activity,
  AlertTriangle,
  Banknote,
  Bell,
  BookOpen,
  CalendarDays,
  Check,
  CheckCircle2,
  CheckCheck,
  CircleUserRound,
  Clock3,
  Copy,
  Download,
  ExternalLink,
  FileCheck2,
  FileText,
  FolderKanban,
  FolderOpen,
  Gauge,
  Globe2,
  GraduationCap,
  Hash,
  LayoutDashboard,
  Link2,
  ListChecks,
  LogOut,
  Menu,
  MessageCircle,
  Pencil,
  Plus,
  ReceiptIndianRupee,
  RefreshCw,
  Search,
  Send,
  Settings,
  ShieldCheck,
  Sparkles,
  TrendingUp,
  Users,
  WalletCards,
  WandSparkles,
  X
} from "lucide-react";
import Image from "next/image";
import {
  useEffect,
  useRef,
  useState,
  type FormEvent,
  type ReactNode
} from "react";
import type {
  Meeting,
  ResourceType,
  TaskPriority,
  TaskStatus,
  TeamRole
} from "@/domain/models";
import {
  can,
  canViewWorkspaceArea,
  safeWorkspaceArea,
  type WorkspaceArea
} from "@/domain/permissions";
import { formatDate, initials, relativeDate } from "@/lib/format";
import { useAuth } from "./auth-provider";
import { Modal } from "./modal";
import { useTeams } from "./teams-provider";

type View = WorkspaceArea;
type ModalName = "task" | "project" | "meeting" | "resource" | "invite" | "finance" | "feedback" | null;

const navigation: Array<{ id: View; label: string; icon: typeof Gauge }> = [
  { id: "overview", label: "Overview", icon: LayoutDashboard },
  { id: "projects", label: "Projects & tasks", icon: FolderKanban },
  { id: "meetings", label: "Meetings & decisions", icon: CalendarDays },
  { id: "resources", label: "Files & resources", icon: FolderOpen },
  { id: "messages", label: "Team messages", icon: MessageCircle },
  { id: "finance", label: "Finance & settlements", icon: WalletCards },
  { id: "mentor", label: "Mentor & reports", icon: GraduationCap },
  { id: "documentation", label: "Project dossier", icon: FileCheck2 },
  { id: "showcase", label: "Public showcase", icon: Globe2 },
  { id: "team", label: "People & roles", icon: Users },
  { id: "settings", label: "Workspace settings", icon: Settings }
];

function Avatar({ name, presence, size = "normal" }: {
  name: string;
  presence?: "online" | "away" | "offline";
  size?: "small" | "normal";
}) {
  return (
    <span className={`avatar ${size === "small" ? "avatar-small" : ""}`} aria-label={name}>
      {initials(name)}
      {presence && <i className={`presence presence-${presence}`} />}
    </span>
  );
}

function Button({ children, variant = "primary", className = "", ...props }: {
  children: ReactNode;
  variant?: "primary" | "secondary" | "ghost";
  className?: string;
} & React.ButtonHTMLAttributes<HTMLButtonElement>) {
  return (
    <button className={`button button-${variant} ${className}`} {...props}>
      {children}
    </button>
  );
}

function Progress({ value }: { value: number }) {
  return (
    <span className="progress" aria-label={`${value}% complete`}>
      <i style={{ width: `${value}%` }} />
    </span>
  );
}

function Pill({ children, tone = "neutral" }: {
  children: ReactNode;
  tone?: "blue" | "green" | "amber" | "red" | "neutral";
}) {
  return <span className={`pill pill-${tone}`}>{children}</span>;
}

export function TeamsWorkspace() {
  const {
    state,
    activeProject,
    loading,
    error,
    retry,
    markNotificationsRead
  } = useTeams();
  const { signOutUser } = useAuth();
  const [view, setView] = useState<View>("overview");
  const [modal, setModal] = useState<ModalName>(null);
  const [mobileNav, setMobileNav] = useState(false);
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const searchRef = useRef<HTMLInputElement>(null);

  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId);
  const currentRole = activeTeam?.members.find((member) => member.uid === state.currentUser.uid)?.role
    ?? "mentor";
  const visibleView = safeWorkspaceArea(currentRole, view);
  const allowedNavigation = navigation.filter((item) => canViewWorkspaceArea(currentRole, item.id));
  const unread = state.notifications.filter((notification) => !notification.read).length;
  const searchResults = (() => {
    const query = searchQuery.trim().toLowerCase();
    if (query.length < 2) return [];
    const tasks = state.projects.flatMap((project) => project.tasks).map((task) => ({
      id: task.id,
      title: task.title,
      subtitle: "Task",
      view: "projects" as View
    }));
    const meetings = state.meetings.map((meeting) => ({
      id: meeting.id,
      title: meeting.title,
      subtitle: "Meeting",
      view: "meetings" as View
    }));
    const resources = canViewWorkspaceArea(currentRole, "resources")
      ? state.resources.map((resource) => ({
          id: resource.id,
          title: resource.title,
          subtitle: "Resource",
          view: "resources" as View
        }))
      : [];
    const people = (activeTeam?.members ?? []).map((member) => ({
      id: member.uid,
      title: member.displayName,
      subtitle: member.responsibility,
      view: "team" as View
    }));
    return [...tasks, ...meetings, ...resources, ...people]
      .filter((result) => `${result.title} ${result.subtitle}`.toLowerCase().includes(query))
      .slice(0, 6);
  })();

  useEffect(() => {
    const requestedView = window.location.hash.slice(1) as View;
    if (navigation.some((item) => item.id === requestedView)) {
      const nextView = safeWorkspaceArea(currentRole, requestedView);
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setView(nextView);
      if (nextView !== requestedView) window.history.replaceState(null, "", `#${nextView}`);
    }
  }, [currentRole]);

  useEffect(() => {
    function handleShortcut(event: KeyboardEvent) {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
        event.preventDefault();
        searchRef.current?.focus();
        searchRef.current?.select();
      }
      if (event.key === "Escape") {
        setSearchQuery("");
        searchRef.current?.blur();
      }
    }
    window.addEventListener("keydown", handleShortcut);
    return () => window.removeEventListener("keydown", handleShortcut);
  }, []);

  function navigate(next: View) {
    const allowed = safeWorkspaceArea(currentRole, next);
    setView(allowed);
    window.history.replaceState(null, "", `#${allowed}`);
    setMobileNav(false);
  }

  async function logout() {
    await signOutUser();
    window.location.assign("/signin");
  }

  const quickAddModal: ModalName =
    visibleView === "team" && can(currentRole, "manage-members") ? "invite"
    : visibleView === "meetings" && can(currentRole, "manage-meetings") ? "meeting"
    : visibleView === "resources" && can(currentRole, "manage-resources") ? "resource"
    : visibleView === "finance" && can(currentRole, "manage-work") ? "finance"
    : visibleView === "mentor" && can(currentRole, "provide-feedback") ? "feedback"
    : (visibleView === "overview" || visibleView === "projects") && can(currentRole, "manage-work") ? "task"
    : null;

  if (!activeTeam || !activeProject) {
    return (
      <main className="workspace-unavailable">
        <Image src="/nexora-logo.png" alt="Nexora" width={44} height={44} priority />
        <span className="section-kicker">NEXORA TEAMS</span>
        <h1>Your workspace is still being prepared.</h1>
        <p>
          We could not find the starter team project yet. Retry the secure workspace setup,
          or sign out and reopen your account.
        </p>
        {error && <div role="alert">{error}</div>}
        <span>
          <Button onClick={retry}><RefreshCw size={16} /> Retry setup</Button>
          <Button variant="secondary" onClick={logout}><LogOut size={16} /> Sign out</Button>
        </span>
      </main>
    );
  }

  return (
    <div className="workspace">
      <aside className={`sidebar ${mobileNav ? "sidebar-open" : ""}`}>
        <div className="brand">
          <Image src="/nexora-logo.png" alt="Nexora" width={38} height={38} priority />
          <div>
            <strong>Nexora</strong>
            <span>Teams</span>
          </div>
          <button className="sidebar-close" onClick={() => setMobileNav(false)} aria-label="Close menu">
            <X size={19} />
          </button>
        </div>

        <div className="team-switcher" aria-label={`${activeTeam.name} active workspace`}>
          <span className="team-mark">{initials(activeTeam.name)}</span>
          <span>
            <strong>{activeTeam.name}</strong>
            <small>{activeTeam.members.length} members</small>
          </span>
          <span className="team-active-state"><i /> Active</span>
        </div>

        <nav className="nav" aria-label="Workspace navigation">
          <p>Workspace</p>
          {allowedNavigation.map((item) => {
            const Icon = item.icon;
            return (
              <button
                className={visibleView === item.id ? "active" : ""}
                key={item.id}
                onClick={() => navigate(item.id)}
              >
                <Icon size={18} />
                <span>{item.label}</span>
                {item.id === "messages" && (
                  <em>{state.conversations.reduce((sum, item) => sum + item.unreadCount, 0)}</em>
                )}
              </button>
            );
          })}
        </nav>

        <div className="sidebar-spacer" />
        <div className="sidebar-guide">
          <span><Sparkles size={16} /></span>
          <strong>Build the team memory</strong>
          <p>Capture decisions and ownership as the work happens.</p>
          <button onClick={() => navigate("meetings")}>Open meeting log</button>
        </div>
        <button className="profile-row" onClick={logout} title="Sign out">
          <Avatar name={state.currentUser.displayName} size="small" />
          <span>
            <strong>{state.currentUser.displayName}</strong>
            <small>{state.currentUser.title}</small>
          </span>
          <LogOut size={16} />
        </button>
      </aside>

      {mobileNav && <button className="mobile-scrim" aria-label="Close menu" onClick={() => setMobileNav(false)} />}

      <main className="main">
        <header className="topbar">
          <button className="mobile-menu" onClick={() => setMobileNav(true)} aria-label="Open menu">
            <Menu size={20} />
          </button>
          <div className="global-search-wrap">
          <label className="global-search">
            <Search size={17} />
            <input
              ref={searchRef}
              aria-label="Search workspace"
              placeholder="Search tasks, meetings and files…"
              value={searchQuery}
              onChange={(event) => setSearchQuery(event.target.value)}
            />
            <kbd>⌘ K</kbd>
          </label>
          {searchQuery.length >= 2 && (
            <div className="search-results">
              <div><strong>Search results</strong><small>{searchResults.length} found</small></div>
              {searchResults.length ? searchResults.map((result) => (
                <button key={result.id} onClick={() => { navigate(result.view); setSearchQuery(""); }}>
                  <Search size={14} />
                  <span><strong>{result.title}</strong><small>{result.subtitle}</small></span>
                </button>
              )) : <p>No workspace items match “{searchQuery}”.</p>}
            </div>
          )}
          </div>
          <div className="topbar-actions">
            {(loading || error) && (
              <button
                className={`workspace-sync ${error ? "workspace-sync-error" : ""}`}
                type="button"
                onClick={error ? retry : undefined}
                aria-label={error ? "Workspace sync failed. Retry." : "Workspace synchronising"}
              >
                {error ? <AlertTriangle size={14} /> : <RefreshCw className="is-spinning" size={14} />}
                <span>{error ? "Sync issue · Retry" : "Synchronising"}</span>
              </button>
            )}
            {canViewWorkspaceArea(currentRole, "settings") && (
              <button className="icon-button" aria-label="Settings" onClick={() => navigate("settings")}>
                <Settings size={18} />
              </button>
            )}
            <div className="notification-wrap">
              <button
                className="icon-button"
                aria-label={`${unread} unread notifications`}
                onClick={() => setNotificationsOpen((open) => !open)}
              >
                <Bell size={18} />
                {unread > 0 && <i className="unread-dot">{unread}</i>}
              </button>
              {notificationsOpen && (
                <div className="notification-popover">
                  <div>
                    <strong>Notifications</strong>
                    <button onClick={markNotificationsRead}>Mark all read</button>
                  </div>
                  {state.notifications.map((notification) => (
                    <button
                      className={notification.read ? "" : "notification-unread"}
                      key={notification.id}
                      onClick={() => {
                        if (notification.href) navigate(notification.href.slice(1) as View);
                        setNotificationsOpen(false);
                      }}
                    >
                      <span><Bell size={15} /></span>
                      <span>
                        <strong>{notification.title}</strong>
                        <small>{notification.body}</small>
                      </span>
                    </button>
                  ))}
                </div>
              )}
            </div>
            {quickAddModal && (
              <Button onClick={() => setModal(quickAddModal)}>
                <Plus size={17} />
                <span>Quick add</span>
              </Button>
            )}
          </div>
        </header>

        <div className="content">
          {error && (
            <div className="workspace-error-banner" role="alert">
              <AlertTriangle size={17} />
              <span>
                <strong>Your latest change may not be synced.</strong>
                <small>{error}</small>
              </span>
              <button type="button" onClick={retry}><RefreshCw size={14} /> Retry</button>
            </div>
          )}
          <div className="workspace-view" key={visibleView}>
            {visibleView === "overview" && <Overview onNavigate={navigate} onModal={setModal} role={currentRole} />}
            {visibleView === "projects" && <Projects onModal={setModal} role={currentRole} />}
            {visibleView === "meetings" && <Meetings onModal={setModal} role={currentRole} />}
            {visibleView === "resources" && <Resources onModal={setModal} />}
            {visibleView === "messages" && <Messages />}
            {visibleView === "finance" && <Finance onModal={setModal} role={currentRole} />}
            {visibleView === "mentor" && <MentorReports onModal={setModal} role={currentRole} />}
            {visibleView === "documentation" && <Documentation role={currentRole} />}
            {visibleView === "showcase" && <Showcase role={currentRole} />}
            {visibleView === "team" && <Team onModal={setModal} role={currentRole} />}
            {visibleView === "settings" && <WorkspaceSettings role={currentRole} />}
          </div>
        </div>
      </main>

      {can(currentRole, "manage-work") && <CreateTaskModal open={modal === "task"} onClose={() => setModal(null)} />}
      {can(currentRole, "manage-projects") && <CreateProjectModal open={modal === "project"} onClose={() => setModal(null)} />}
      {can(currentRole, "manage-meetings") && <CreateMeetingModal open={modal === "meeting"} onClose={() => setModal(null)} />}
      {can(currentRole, "manage-resources") && <CreateResourceModal open={modal === "resource"} onClose={() => setModal(null)} />}
      {can(currentRole, "manage-members") && <InviteModal open={modal === "invite"} onClose={() => setModal(null)} />}
      {can(currentRole, "manage-work") && <FinanceModal open={modal === "finance"} onClose={() => setModal(null)} />}
      {can(currentRole, "provide-feedback") && <FeedbackModal open={modal === "feedback"} onClose={() => setModal(null)} />}
    </div>
  );
}

function PageHeading({ eyebrow, title, description, actions }: {
  eyebrow?: string;
  title: string;
  description: string;
  actions?: ReactNode;
}) {
  return (
    <div className="page-heading">
      <div>
        {eyebrow && <span>{eyebrow}</span>}
        <h1>{title}</h1>
        <p>{description}</p>
      </div>
      {actions && <div className="page-actions">{actions}</div>}
    </div>
  );
}

function Overview({ onNavigate, onModal, role }: {
  onNavigate: (view: View) => void;
  onModal: (modal: ModalName) => void;
  role: TeamRole;
}) {
  const { state, activeProject } = useTeams();
  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId)!;
  const openTasks = activeProject.tasks.filter((task) => task.status !== "done");
  const completed = activeProject.tasks.filter((task) => task.status === "done").length;
  const upcoming = [...openTasks]
    .filter((task) => task.dueDate)
    .sort((a, b) => (a.dueDate ?? "").localeCompare(b.dueDate ?? ""))
    .slice(0, 4);
  const urgentCount = openTasks.filter((task) => task.priority === "urgent").length;
  const unreadMessages = state.conversations.reduce((sum, item) => sum + item.unreadCount, 0);
  const channelCount = state.conversations.filter((item) => item.kind === "channel").length;

  return (
    <>
      <PageHeading
        eyebrow="Team workspace"
        title={`Welcome back, ${state.currentUser.displayName}`}
        description={`Here is what ${activeTeam.name} needs to move forward today.`}
        actions={can(role, "manage-work") || can(role, "manage-meetings") ? (
          <>
            {can(role, "manage-meetings") && (
              <Button variant="secondary" onClick={() => onModal("meeting")}>
                <CalendarDays size={16} /> Schedule meeting
              </Button>
            )}
            {can(role, "manage-work") && <Button onClick={() => onModal("task")}><Plus size={16} /> Add task</Button>}
          </>
        ) : undefined}
      />

      <section className="metric-grid">
        <Metric onClick={() => onNavigate("projects")} icon={<ListChecks />} label="Open tasks" value={String(openTasks.length)} detail={`${completed} completed`} />
        <Metric onClick={() => onNavigate("projects")} icon={<Clock3 />} label="Due this week" value={String(upcoming.length)} detail={`${urgentCount} marked urgent`} tone="amber" />
        <Metric onClick={() => onNavigate("projects")} icon={<Gauge />} label="Project progress" value={`${activeProject.progress}%`} detail="Open delivery workspace" tone="green" />
        <Metric onClick={() => onNavigate("messages")} icon={<MessageCircle />} label="Unread messages" value={String(unreadMessages)} detail={`Across ${channelCount} channels`} />
      </section>

      <section className="overview-grid">
        <div className="panel project-focus">
          <div className="panel-head">
            <div>
              <span className="section-kicker">Active project</span>
              <h2>{activeProject.name}</h2>
            </div>
            <Pill tone="blue">In progress</Pill>
          </div>
          <p>{activeProject.summary}</p>
          <div className="project-progress">
            <div>
              <span>Overall progress</span>
              <strong>{activeProject.progress}%</strong>
            </div>
            <Progress value={activeProject.progress} />
          </div>
          <div className="milestone-list">
            {activeProject.milestones.map((milestone, index) => (
              <div key={milestone.id}>
                <span className={`milestone-index ${milestone.status === "completed" ? "complete" : ""}`}>
                  {milestone.status === "completed" ? <Check size={14} /> : index + 1}
                </span>
                <span>
                  <strong>{milestone.title}</strong>
                  <small>{formatDate(milestone.dueDate)}</small>
                </span>
                <Progress value={milestone.progress} />
              </div>
            ))}
          </div>
          <button className="text-link" onClick={() => onNavigate("projects")}>Open project workspace <ExternalLink size={14} /></button>
        </div>

        <div className="panel">
          <div className="panel-head">
            <div>
              <span className="section-kicker">Focus</span>
              <h2>Upcoming deadlines</h2>
            </div>
            <button className="text-button" onClick={() => onNavigate("projects")}>View all</button>
          </div>
          <div className="deadline-list">
            {upcoming.map((task) => {
              const owner = activeTeam.members.find((member) => member.uid === task.ownerId);
              return (
                <button key={task.id} onClick={() => onNavigate("projects")}>
                  <span className={`date-tile ${task.priority === "urgent" ? "date-urgent" : ""}`}>
                    <strong>{new Date(`${task.dueDate}T00:00:00`).getDate()}</strong>
                    <small>{new Date(`${task.dueDate}T00:00:00`).toLocaleDateString("en", { month: "short" })}</small>
                  </span>
                  <span>
                    <strong>{task.title}</strong>
                    <small>{owner?.displayName ?? "Unassigned"} · {relativeDate(task.dueDate!)}</small>
                  </span>
                  <Pill tone={task.priority === "urgent" ? "red" : "neutral"}>{task.priority}</Pill>
                </button>
              );
            })}
          </div>
        </div>
      </section>

      <section className="overview-grid lower-grid">
        <div className="panel">
          <div className="panel-head">
            <div>
              <span className="section-kicker">Next up</span>
              <h2>Meeting and decisions</h2>
            </div>
            <button className="text-button" onClick={() => onNavigate("meetings")}>Open log</button>
          </div>
          <MeetingPreview meeting={state.meetings[0]} />
        </div>
        <div className="panel">
          <div className="panel-head">
            <div>
              <span className="section-kicker">Team pulse</span>
              <h2>Who is working on what</h2>
            </div>
            <button className="text-button" onClick={() => onNavigate("team")}>
              {can(role, "manage-members") ? "Manage" : "View team"}
            </button>
          </div>
          <div className="member-focus-list">
            {activeTeam.members.map((member) => {
              const task = activeProject.tasks.find((item) => item.ownerId === member.uid && item.status !== "done");
              return (
                <div key={member.uid}>
                  <Avatar name={member.displayName} presence={member.presence} />
                  <span>
                    <strong>{member.displayName}</strong>
                    <small>{task?.title ?? member.responsibility}</small>
                  </span>
                  <Pill tone={member.presence === "online" ? "green" : "neutral"}>{member.presence}</Pill>
                </div>
              );
            })}
          </div>
        </div>
      </section>
      <section className="overview-bottom-grid">
        <div className="panel activity-panel">
          <div className="panel-head">
            <div><span className="section-kicker">Live workspace</span><h2>Recent activity</h2></div>
            <Activity size={18} />
          </div>
          {state.activity.slice(0, 4).map((event) => {
            const actor = activeTeam.members.find((member) => member.uid === event.actorId);
            const actorName = actor?.displayName ?? "Team member";
            return (
              <div className="activity-row" key={event.id}>
                <Avatar name={actorName} size="small" />
                <span><strong>{actorName}</strong> {event.text}<small>{formatDate(event.createdAt, { hour: "numeric", minute: "2-digit" })}</small></span>
              </div>
            );
          })}
        </div>
        {canViewWorkspaceArea(role, "finance") && (
          <button className="panel overview-module-card finance-module" onClick={() => onNavigate("finance")}>
            <span><WalletCards size={19} /></span>
            <div><small>TEAM FINANCE</small><strong>₹{state.finances.filter((item) => item.status === "open").reduce((sum, item) => sum + item.amount, 0).toLocaleString("en-IN")} unsettled</strong><p>Open the shared ledger and settlement suggestions.</p></div>
            <ArrowRightIcon />
          </button>
        )}
        <button className="panel overview-module-card mentor-module" onClick={() => onNavigate("mentor")}>
          <span><GraduationCap size={19} /></span>
          <div><small>MENTOR PULSE</small><strong>{state.feedback.filter((item) => item.status === "open").length} feedback items open</strong><p>Review guidance or generate this week’s progress report.</p></div>
          <ArrowRightIcon />
        </button>
      </section>
    </>
  );
}

function ArrowRightIcon() {
  return <span className="module-arrow">→</span>;
}

function Metric({ icon, label, value, detail, tone = "blue", onClick }: {
  icon: ReactNode;
  label: string;
  value: string;
  detail: string;
  tone?: "blue" | "green" | "amber";
  onClick?: () => void;
}) {
  const content = (
    <>
      <span className={`metric-icon metric-${tone}`}>{icon}</span>
      <div>
        <small>{label}</small>
        <strong>{value}</strong>
        <p>{detail}</p>
      </div>
    </>
  );
  return onClick ? (
    <button type="button" className="metric-card metric-card-action" onClick={onClick} aria-label={`${label}: ${value}. ${detail}`}>
      {content}
    </button>
  ) : <div className="metric-card">{content}</div>;
}

function Projects({ onModal, role }: { onModal: (modal: ModalName) => void; role: TeamRole }) {
  const { activeProject, state, moveTask } = useTeams();
  const [filter, setFilter] = useState("all");
  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId)!;
  const columns: Array<{ id: TaskStatus; label: string }> = [
    { id: "backlog", label: "Backlog" },
    { id: "in-progress", label: "In progress" },
    { id: "review", label: "Review" },
    { id: "done", label: "Done" }
  ];

  return (
    <>
      <PageHeading
        eyebrow="Delivery"
        title="Projects & tasks"
        description="Connect day-to-day ownership to the milestones your team must deliver."
        actions={can(role, "manage-projects") || can(role, "manage-work") ? (
          <>
            {can(role, "manage-projects") && <Button variant="secondary" onClick={() => onModal("project")}><Plus size={16} /> New project</Button>}
            {can(role, "manage-work") && <Button onClick={() => onModal("task")}><Plus size={16} /> Add task</Button>}
          </>
        ) : undefined}
      />

      <section className="project-summary panel">
        <div>
          <span className="project-avatar"><FolderKanban size={23} /></span>
          <div>
            <div className="project-title-row">
              <h2>{activeProject.name}</h2>
              <Pill tone="blue">{activeProject.status}</Pill>
            </div>
            <p>{activeProject.summary}</p>
          </div>
        </div>
        <div className="project-summary-stats">
          <span><small>Deadline</small><strong>{formatDate(activeProject.deadline)}</strong></span>
          <span><small>Milestones</small><strong>{activeProject.milestones.length}</strong></span>
          <span><small>Progress</small><strong>{activeProject.progress}%</strong></span>
        </div>
      </section>

      <div className="board-toolbar">
        <div className="segmented">
          {["all", "mine", "urgent"].map((item) => (
            <button className={filter === item ? "active" : ""} key={item} onClick={() => setFilter(item)}>
              {item === "all" ? "All tasks" : item === "mine" ? "Assigned to me" : "Urgent"}
            </button>
          ))}
        </div>
        <span>{activeProject.tasks.length} tasks</span>
      </div>

      <section className="task-board">
        {columns.map((column) => {
          const tasks = activeProject.tasks.filter((task) => {
            if (task.status !== column.id) return false;
            if (filter === "mine") return task.ownerId === state.currentUser.uid;
            if (filter === "urgent") return task.priority === "urgent";
            return true;
          });
          return (
            <div className="task-column" key={column.id}>
              <div className="task-column-head">
                <span><i className={`status-dot status-${column.id}`} />{column.label}</span>
                <em>{tasks.length}</em>
              </div>
              <div className="task-column-body">
                {tasks.map((task) => {
                  const owner = activeTeam.members.find((member) => member.uid === task.ownerId);
                  return (
                    <article className="task-card" key={task.id}>
                      <div className="task-card-top">
                        <Pill tone={task.priority === "urgent" ? "red" : task.priority === "high" ? "amber" : "neutral"}>
                          {task.priority}
                        </Pill>
                        <span className="task-signals" aria-label={`${task.commentCount} comments and ${task.attachmentCount} attachments`}>
                          <span><MessageCircle size={13} />{task.commentCount}</span>
                          <span><FileText size={13} />{task.attachmentCount}</span>
                        </span>
                      </div>
                      <h3>{task.title}</h3>
                      <p>{task.description}</p>
                      <div className="task-labels">{task.labels.map((label) => <span key={label}>#{label}</span>)}</div>
                      <div className="task-meta">
                        <span><CalendarDays size={14} />{task.dueDate ? formatDate(task.dueDate, { day: "numeric", month: "short" }) : "No date"}</span>
                        {owner ? <Avatar name={owner.displayName} size="small" /> : <CircleUserRound size={25} />}
                      </div>
                      {can(role, "manage-work") && (
                        <label className="move-task">
                          <span>Move to</span>
                          <select value={task.status} onChange={(event) => moveTask(task.id, event.target.value as TaskStatus)}>
                            {columns.map((option) => <option value={option.id} key={option.id}>{option.label}</option>)}
                          </select>
                        </label>
                      )}
                    </article>
                  );
                })}
                {can(role, "manage-work") && <button className="add-card" onClick={() => onModal("task")}><Plus size={16} /> Add task</button>}
              </div>
            </div>
          );
        })}
      </section>
    </>
  );
}

function MeetingPreview({ meeting }: { meeting?: Meeting }) {
  if (!meeting) {
    return (
      <div className="empty-hint">
        <CalendarDays size={18} />
        No meeting is scheduled yet.
      </div>
    );
  }
  return (
    <div className="meeting-preview">
      <span className="calendar-tile">
        <strong>{new Date(meeting.scheduledAt).getDate()}</strong>
        <small>{new Date(meeting.scheduledAt).toLocaleDateString("en", { month: "short" })}</small>
      </span>
      <div>
        <Pill tone="blue">{meeting.status}</Pill>
        <h3>{meeting.title}</h3>
        <p><Clock3 size={14} /> {formatDate(meeting.scheduledAt, { weekday: "short", hour: "numeric", minute: "2-digit" })} · {meeting.durationMinutes} min</p>
        <div className="agenda-tags">{meeting.agenda.map((item) => <span key={item}>{item}</span>)}</div>
      </div>
    </div>
  );
}

function Meetings({ onModal, role }: { onModal: (modal: ModalName) => void; role: TeamRole }) {
  const { state } = useTeams();

  return (
    <>
      <PageHeading
        eyebrow="Team memory"
        title="Meetings & decisions"
        description="Turn discussions into searchable decisions, owners and action items."
        actions={can(role, "manage-meetings")
          ? <Button onClick={() => onModal("meeting")}><Plus size={16} /> Schedule meeting</Button>
          : undefined}
      />
      <section className="meeting-layout">
        <div>
          <div className="section-title"><h2>Meeting log</h2><Pill tone="neutral">{state.meetings.length} meetings</Pill></div>
          <div className="meeting-cards">
            {state.meetings.map((meeting) => (
              <article className="panel meeting-card" key={meeting.id}>
                <MeetingPreview meeting={meeting} />
                {meeting.notes && <p className="meeting-notes">{meeting.notes}</p>}
                <div className="meeting-counts">
                  <span><ShieldCheck size={15} /> {meeting.decisions.length} decision{meeting.decisions.length === 1 ? "" : "s"}</span>
                  <span><ListChecks size={15} /> {meeting.actionItems.length} action item{meeting.actionItems.length === 1 ? "" : "s"}</span>
                  <span><Users size={15} /> {meeting.attendeeIds.length} attendees</span>
                </div>
              </article>
            ))}
          </div>
        </div>
        <aside className="panel decision-log">
          <div className="panel-head">
            <div><span className="section-kicker">Permanent record</span><h2>Decision log</h2></div>
            <ShieldCheck size={20} />
          </div>
          {state.meetings.flatMap((meeting) => meeting.decisions).map((decision) => (
            <div className="decision-item" key={decision.id}>
              <span><Check size={14} /></span>
              <div>
                <strong>{decision.summary}</strong>
                <p>{decision.rationale}</p>
                <small>{formatDate(decision.createdAt)}</small>
              </div>
            </div>
          ))}
          <div className="empty-hint">
            <BookOpen size={18} />
            Decisions stay linked to their meeting and project—no searching old chat threads.
          </div>
        </aside>
      </section>
    </>
  );
}

const resourceIcons: Record<ResourceType, typeof Link2> = {
  link: Link2,
  file: FileText,
  repository: FolderKanban,
  design: Sparkles,
  document: BookOpen
};

function Resources({ onModal }: { onModal: (modal: ModalName) => void }) {
  const { state } = useTeams();
  const [query, setQuery] = useState("");
  const filtered = state.resources.filter((resource) =>
    `${resource.title} ${resource.description} ${resource.category}`.toLowerCase().includes(query.toLowerCase())
  );

  return (
    <>
      <PageHeading
        eyebrow="Shared knowledge"
        title="Files & resources"
        description="One reliable place for the links, documents and repositories your team actually uses."
        actions={<Button onClick={() => onModal("resource")}><Plus size={16} /> Add resource</Button>}
      />
      <label className="resource-search">
        <Search size={17} />
        <input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search resources…" />
      </label>
      <section className="resource-grid">
        {filtered.map((resource) => {
          const Icon = resourceIcons[resource.type];
          return (
            <a className="panel resource-card" href={resource.url} target="_blank" rel="noreferrer" key={resource.id}>
              <div className="resource-card-head">
                <span><Icon size={21} /></span>
                <ExternalLink size={16} />
              </div>
              <Pill tone="neutral">{resource.category}</Pill>
              <h2>{resource.title}</h2>
              <p>{resource.description}</p>
              <small>Added {formatDate(resource.createdAt)}</small>
            </a>
          );
        })}
      </section>
    </>
  );
}

function Messages() {
  const { state, activeProject, sendMessage, markConversationRead } = useTeams();
  const [conversationId, setConversationId] = useState(state.conversations[0]?.id ?? "");
  const [message, setMessage] = useState("");
  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId)!;
  const conversation = state.conversations.find((item) => item.id === conversationId);
  const messages = state.messages.filter((item) => item.conversationId === conversationId);
  const openTasks = activeProject.tasks.filter((task) => task.status !== "done");
  const dueTasks = openTasks.filter((task) => task.dueDate);
  const nextMeeting = [...state.meetings]
    .filter((meeting) => meeting.status === "scheduled")
    .sort((a, b) => a.scheduledAt.localeCompare(b.scheduledAt))[0];
  const latestDecision = state.meetings.flatMap((meeting) => meeting.decisions)[0];

  function submit(event: FormEvent) {
    event.preventDefault();
    if (!message.trim()) return;
    sendMessage(conversationId, message.trim());
    setMessage("");
  }

  return (
    <>
      <PageHeading
        eyebrow="Communication"
        title="Team messages"
        description="Fast conversation beside the work—with tasks and decisions still recorded where they belong."
      />
      <label className="mobile-channel-picker">
        <span>Channel</span>
        <select
          value={conversationId}
          onChange={(event) => {
            setConversationId(event.target.value);
            markConversationRead(event.target.value);
          }}
        >
          {state.conversations.filter((item) => item.kind === "channel").map((item) => (
            <option value={item.id} key={item.id}>#{item.name}</option>
          ))}
        </select>
      </label>
      <section className="messages-shell">
        <aside className="channel-list">
          <div>
            <strong>Channels</strong>
          </div>
          {state.conversations.filter((item) => item.kind === "channel").map((item) => (
            <button
              className={item.id === conversationId ? "active" : ""}
              onClick={() => {
                setConversationId(item.id);
                markConversationRead(item.id);
              }}
              key={item.id}
            >
              <Hash size={16} />
              <span>{item.name}</span>
              {item.unreadCount > 0 && <em>{item.unreadCount}</em>}
            </button>
          ))}
          <p>Team presence</p>
          <div className="presence-list">
            {activeTeam.members.slice(1).map((member) => (
              <div key={member.uid}>
              <Avatar name={member.displayName} presence={member.presence} size="small" />
                <span><strong>{member.displayName}</strong><small>{member.presence}</small></span>
              </div>
            ))}
          </div>
        </aside>
        <div className="chat">
          <header>
            <div>
              <strong><Hash size={17} /> {conversation?.name}</strong>
              <small>{conversation?.description}</small>
            </div>
            <span>{conversation?.participantIds.length} members</span>
          </header>
          <div className="chat-messages">
            <div className="channel-start">
              <span><Hash size={24} /></span>
              <h2>Welcome to #{conversation?.name}</h2>
              <p>This is the beginning of the channel.</p>
            </div>
            {messages.map((item) => {
              const author = activeTeam.members.find((member) => member.uid === item.authorId);
              return (
                <article className="message" key={item.id}>
                  <Avatar name={author?.displayName ?? "Member"} />
                  <div>
                    <div><strong>{author?.displayName}</strong><small>{formatDate(item.createdAt, { hour: "numeric", minute: "2-digit" })}</small></div>
                    <p>{item.body}</p>
                    {Object.keys(item.reactions).length > 0 && (
                      <div className="reactions">{Object.entries(item.reactions).map(([emoji, uids]) => <span key={emoji}>{emoji} {uids.length}</span>)}</div>
                    )}
                  </div>
                </article>
              );
            })}
          </div>
          <form className="message-composer" onSubmit={submit}>
            <input value={message} onChange={(event) => setMessage(event.target.value)} placeholder={`Message #${conversation?.name}`} />
            <button className="send-button" aria-label="Send message"><Send size={17} /></button>
          </form>
        </div>
        <aside className="chat-context">
          <strong>Workspace context</strong>
          <div>
            <span><ListChecks size={17} /></span>
            <p><strong>{openTasks.length} open tasks</strong><small>{dueTasks.length} with deadlines</small></p>
          </div>
          <div>
            <span><CalendarDays size={17} /></span>
            <p><strong>Next meeting</strong><small>{nextMeeting ? formatDate(nextMeeting.scheduledAt, { weekday: "short", hour: "numeric", minute: "2-digit" }) : "Nothing scheduled"}</small></p>
          </div>
          <div>
            <span><ShieldCheck size={17} /></span>
            <p><strong>{latestDecision ? "Latest decision" : "No decisions yet"}</strong><small>{latestDecision?.summary ?? "Capture decisions in the meeting log"}</small></p>
          </div>
        </aside>
      </section>
    </>
  );
}

function Team({ onModal, role }: { onModal: (modal: ModalName) => void; role: TeamRole }) {
  const { state, resetDemo, demo } = useTeams();
  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId)!;
  const pendingInvitations = state.invitations.filter((item) => item.status === "pending");

  return (
    <>
      <PageHeading
        eyebrow="Team identity"
        title="People & roles"
        description="Make ownership visible so every teammate knows who is responsible for what."
        actions={can(role, "manage-members")
          ? <Button onClick={() => onModal("invite")}><Plus size={16} /> Invite teammate</Button>
          : undefined}
      />
      <section className="team-grid">
        {activeTeam.members.map((member) => (
          <article className="panel member-card" key={member.uid}>
            <div className="member-card-head">
              <Avatar name={member.displayName} presence={member.presence} />
              <Pill tone={member.presence === "online" ? "green" : "neutral"}>{member.presence}</Pill>
            </div>
            <h2>{member.displayName}</h2>
            <p>{member.email}</p>
            <Pill tone={member.role === "owner" || member.role === "admin" ? "blue" : member.role === "mentor" ? "amber" : "neutral"}>{member.role}</Pill>
            <div className="responsibility">
              <small>Primary responsibility</small>
              <strong>{member.responsibility}</strong>
            </div>
          </article>
        ))}
      </section>
      {can(role, "manage-members") && (
        <section className="panel invitations-panel">
          <div className="panel-head">
            <div><span className="section-kicker">Access</span><h2>Pending invitations</h2></div>
            <Pill tone="neutral">{pendingInvitations.length} pending</Pill>
          </div>
          {pendingInvitations.map((invite) => (
            <div className="invite-row" key={invite.id}>
              <span className="invite-icon"><Send size={16} /></span>
              <span><strong>{invite.email}</strong><small>{invite.responsibility}</small></span>
              <Pill tone="blue">{invite.role}</Pill>
              <small>Expires {formatDate(invite.expiresAt)}</small>
              <Pill tone="amber">Awaiting acceptance</Pill>
            </div>
          ))}
          {!pendingInvitations.length && (
            <div className="empty-hint">
              <Users size={16} />
              <span>No invitations are pending. Invite a teammate when you are ready to collaborate.</span>
            </div>
          )}
        </section>
      )}
      {demo && <button className="reset-demo" onClick={resetDemo}>Reset demo workspace</button>}
    </>
  );
}

function Finance({ onModal, role }: { onModal: (modal: ModalName) => void; role: TeamRole }) {
  const { state, settleFinance } = useTeams();
  const team = state.teams.find((item) => item.id === state.activeTeamId)!;
  const expenses = state.finances.filter((item) => item.kind === "expense");
  const contributions = state.finances.filter((item) => item.kind === "contribution");
  const open = expenses.filter((item) => item.status === "open");
  const totalSpent = expenses.reduce((sum, item) => sum + item.amount, 0);
  const totalContributed = contributions.reduce((sum, item) => sum + item.amount, 0);
  const unsettled = open.reduce((sum, item) => sum + item.amount, 0);

  return (
    <>
      <PageHeading
        eyebrow="Phase 5 · Team money"
        title="Finance & settlements"
        description="A transparent record of what the team spent, who paid and what still needs to be settled."
        actions={<Button onClick={() => onModal("finance")}><Plus size={16} /> Record transaction</Button>}
      />
      <section className="finance-metrics">
        <Metric icon={<ReceiptIndianRupee />} label="Project spending" value={`₹${totalSpent.toLocaleString("en-IN")}`} detail={`${expenses.length} recorded expenses`} />
        <Metric icon={<Banknote />} label="Team contributions" value={`₹${totalContributed.toLocaleString("en-IN")}`} detail="Available project pool" tone="green" />
        <Metric icon={<AlertTriangle />} label="Needs settlement" value={`₹${unsettled.toLocaleString("en-IN")}`} detail={`${open.length} open transaction${open.length === 1 ? "" : "s"}`} tone="amber" />
      </section>

      <section className="finance-layout">
        <div className="panel finance-ledger">
          <div className="panel-head">
            <div><span className="section-kicker">Shared ledger</span><h2>All transactions</h2></div>
            <button className="export-button" onClick={() => window.print()}><Download size={14} /> Export</button>
          </div>
          <div className="ledger-head">
            <span>Transaction</span><span>Paid by</span><span>Amount</span><span>Status</span><span />
          </div>
          {state.finances.map((entry) => {
            const payer = team.members.find((member) => member.uid === entry.paidBy);
            return (
              <div className="ledger-row" key={entry.id}>
                <span className="ledger-title">
                  <i className={entry.kind === "contribution" ? "contribution-icon" : ""}>
                    {entry.kind === "contribution" ? <Banknote size={16} /> : <ReceiptIndianRupee size={16} />}
                  </i>
                  <span><strong>{entry.title}</strong><small>{entry.category} · {formatDate(entry.createdAt)}</small></span>
                </span>
                <span className="ledger-payer"><Avatar name={payer?.displayName ?? "Member"} size="small" />{payer?.displayName ?? "Member"}</span>
                <strong className={entry.kind === "contribution" ? "money-positive" : ""}>
                  {entry.kind === "contribution" ? "+" : ""}₹{entry.amount.toLocaleString("en-IN")}
                </strong>
                <Pill tone={entry.status === "settled" ? "green" : "amber"}>{entry.status}</Pill>
                {entry.status === "open"
                  ? can(role, "manage-projects")
                    ? <button className="settle-button" onClick={() => settleFinance(entry.id)}>Mark settled</button>
                    : <span className="permission-note">Manager settles</span>
                  : <CheckCheck size={17} className="settled-check" />}
              </div>
            );
          })}
        </div>

        <aside className="panel settlement-card">
          <div className="panel-head">
            <div><span className="section-kicker">Suggested settlement</span><h2>Make the team square</h2></div>
            <WalletCards size={20} />
          </div>
          {open.length ? (
            <>
              {open.slice(0, 3).map((entry) => {
                const payer = team.members.find((member) => member.uid === entry.paidBy)!;
                const share = Math.round(entry.amount / entry.participantIds.length);
                return (
                  <div className="settlement-suggestion" key={entry.id}>
                    <Avatar name={payer.displayName} size="small" />
                    <span><strong>Each participant owes {payer.displayName}</strong><small>₹{share.toLocaleString("en-IN")} for {entry.title}</small></span>
                  </div>
                );
              })}
              <div className="settlement-note"><ShieldCheck size={16} />Nexora records settlements—it never moves money.</div>
            </>
          ) : (
            <div className="all-settled"><CheckCheck size={24} /><strong>Everything is settled</strong><p>No teammate is waiting for reimbursement.</p></div>
          )}
        </aside>
      </section>
    </>
  );
}

function MentorReports({ onModal, role }: { onModal: (modal: ModalName) => void; role: TeamRole }) {
  const { state, resolveFeedback, generateWeeklyReport, activeProject } = useTeams();
  const openFeedback = state.feedback.filter((item) => item.status === "open");
  const latestReport = state.weeklyReports[0];
  const team = state.teams.find((item) => item.id === state.activeTeamId)!;
  const mentor = team.members.find((member) => member.role === "mentor");

  return (
    <>
      <PageHeading
        eyebrow="Phase 6 · Guided progress"
        title="Mentor feedback & reports"
        description="Give mentors a clean progress view and convert every useful comment into accountable work."
        actions={can(role, "provide-feedback") || can(role, "manage-work") ? (
          <>
            {can(role, "provide-feedback") && <Button variant="secondary" onClick={() => onModal("feedback")}><Plus size={16} /> Add feedback</Button>}
            {can(role, "manage-work") && <Button onClick={generateWeeklyReport}><WandSparkles size={16} /> Generate weekly report</Button>}
          </>
        ) : undefined}
      />
      <section className="mentor-summary">
        <div className="panel mentor-pulse">
          <span className="mentor-avatar">{initials(mentor?.displayName ?? "No mentor")}</span>
          <div>
            <small>PROJECT MENTOR</small>
            <strong>{mentor?.displayName ?? "No mentor connected"}</strong>
            <p>{mentor?.responsibility ?? "Invite a mentor to review progress and leave accountable feedback."}</p>
          </div>
          <Pill tone={mentor ? "green" : "neutral"}>{mentor ? "Active" : "Not connected"}</Pill>
        </div>
        <div className="panel mentor-stat"><span><MessageCircle size={18} /></span><div><strong>{openFeedback.length}</strong><small>open feedback items</small></div></div>
        <div className="panel mentor-stat"><span><TrendingUp size={18} /></span><div><strong>{activeProject.progress}%</strong><small>project completion</small></div></div>
      </section>

      <section className="mentor-layout">
        <div className="panel feedback-panel">
          <div className="panel-head">
            <div><span className="section-kicker">Feedback inbox</span><h2>Mentor guidance</h2></div>
            <Pill tone="neutral">{state.feedback.length} total</Pill>
          </div>
          {state.feedback.map((item) => {
            const author = team.members.find((member) => member.uid === item.mentorId);
            return (
              <article className={`feedback-item ${item.status === "resolved" ? "feedback-resolved" : ""}`} key={item.id}>
                <span className={`feedback-priority feedback-${item.priority}`} />
                <div>
                  <div><strong>{item.topic}</strong><Pill tone={item.priority === "blocking" ? "red" : item.priority === "important" ? "amber" : "neutral"}>{item.priority}</Pill></div>
                  <p>{item.body}</p>
                  <small>{author?.displayName ?? "Team mentor"} · {formatDate(item.createdAt)}</small>
                </div>
                {item.status === "open" && (can(role, "manage-work") || (role === "mentor" && item.mentorId === state.currentUser.uid))
                  ? <button onClick={() => resolveFeedback(item.id)}><Check size={14} /> Resolve</button>
                  : item.status === "resolved"
                    ? <span className="resolved-label"><CheckCheck size={14} /> Resolved</span>
                    : null}
              </article>
            );
          })}
        </div>

        <aside className="panel report-panel">
          <div className="panel-head">
            <div><span className="section-kicker">Latest report</span><h2>Weekly progress</h2></div>
            <Sparkles size={19} />
          </div>
          {latestReport ? (
            <>
              <div className="report-date">{formatDate(latestReport.weekStart)} — {formatDate(latestReport.weekEnd)}</div>
              <p className="report-summary">{latestReport.summary}</p>
              <ReportList title="Wins" items={latestReport.wins} tone="green" />
              <ReportList title="Blockers" items={latestReport.blockers} tone="amber" />
              <ReportList title="Next steps" items={latestReport.nextSteps} tone="blue" />
              <div className="assistant-label"><Sparkles size={13} /> Generated from live workspace activity</div>
            </>
          ) : <p>No weekly report yet.</p>}
        </aside>
      </section>

      {state.weeklyReports.length > 1 && (
        <section className="report-history">
          <div className="section-title"><h2>Report history</h2><Pill tone="neutral">{state.weeklyReports.length} reports</Pill></div>
          {state.weeklyReports.slice(1).map((report) => (
            <div className="panel" key={report.id}><strong>{formatDate(report.weekStart)} – {formatDate(report.weekEnd)}</strong><p>{report.summary}</p></div>
          ))}
        </section>
      )}
    </>
  );
}

function ReportList({ title, items, tone }: { title: string; items: string[]; tone: "green" | "amber" | "blue" }) {
  return (
    <div className={`report-list report-${tone}`}>
      <strong>{title}</strong>
      {items.map((item) => <p key={item}><Check size={13} />{item}</p>)}
    </div>
  );
}

function Documentation({ role }: { role: TeamRole }) {
  const { state, activeProject, updateDossier } = useTeams();
  const editable = can(role, "manage-work");
  const dossier = state.dossiers.find((item) => item.projectId === activeProject.id) ?? {
    projectId: activeProject.id,
    problem: "",
    solution: "",
    implementation: "",
    impact: "",
    technologies: [],
    updatedAt: new Date().toISOString()
  };
  const [draft, setDraft] = useState({
    problem: dossier.problem,
    solution: dossier.solution,
    implementation: dossier.implementation,
    impact: dossier.impact,
    technologies: dossier.technologies.join(", ")
  });
  const completeFields = [draft.problem, draft.solution, draft.implementation, draft.impact]
    .filter((item) => item.trim().length > 20).length;
  const completeness = Math.round((completeFields / 4) * 100);
  const [saved, setSaved] = useState(false);

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!editable) return;
    updateDossier({
      problem: draft.problem,
      solution: draft.solution,
      implementation: draft.implementation,
      impact: draft.impact,
      technologies: draft.technologies.split(",").map((item) => item.trim()).filter(Boolean)
    });
    setSaved(true);
    window.setTimeout(() => setSaved(false), 1800);
  }

  return (
    <>
      <PageHeading
        eyebrow="Phase 7 · Project memory"
        title="Final project dossier"
        description="Build the report continuously from real project context instead of reconstructing everything before submission."
        actions={
          <>
            <Button variant="secondary" onClick={() => window.print()}><Download size={16} /> Export PDF</Button>
            {editable && <Button type="submit" form="dossier-form">{saved ? <CheckCheck size={16} /> : <FileCheck2 size={16} />}{saved ? "Saved" : "Save dossier"}</Button>}
          </>
        }
      />
      <section className="dossier-status panel">
        <div><span className="dossier-score">{completeness}%</span><span><strong>Documentation completeness</strong><small>{completeFields} of 4 core sections ready</small></span></div>
        <Progress value={completeness} />
        <span>Last updated {formatDate(dossier.updatedAt)}</span>
      </section>
      <section className="dossier-layout">
        <form className="panel dossier-editor" id="dossier-form" onSubmit={submit}>
          <DossierField readOnly={!editable} number="01" label="Problem" name="problem" value={draft.problem} onChange={(value) => setDraft((current) => ({ ...current, problem: value }))} prompt="What real problem did the team observe?" />
          <DossierField readOnly={!editable} number="02" label="Solution" name="solution" value={draft.solution} onChange={(value) => setDraft((current) => ({ ...current, solution: value }))} prompt="What did the team build and for whom?" />
          <DossierField readOnly={!editable} number="03" label="Implementation" name="implementation" value={draft.implementation} onChange={(value) => setDraft((current) => ({ ...current, implementation: value }))} prompt="How does the system work?" />
          <DossierField readOnly={!editable} number="04" label="Impact" name="impact" value={draft.impact} onChange={(value) => setDraft((current) => ({ ...current, impact: value }))} prompt="What changes if the solution succeeds?" />
          <label className="dossier-tech-field"><span>Technologies</span><input readOnly={!editable} name="technologies" value={draft.technologies} onChange={(event) => setDraft((current) => ({ ...current, technologies: event.target.value }))} placeholder="Next.js, Firebase, Python" /></label>
        </form>
        <aside className="panel dossier-preview">
          <div className="panel-head"><div><span className="section-kicker">Live preview</span><h2>{activeProject.name}</h2></div><FileText size={19} /></div>
          <span className="preview-label">Problem statement</span><p>{draft.problem}</p>
          <span className="preview-label">Proposed solution</span><p>{draft.solution}</p>
          <span className="preview-label">Technical approach</span><p>{draft.implementation}</p>
          <div className="preview-technologies">{draft.technologies.split(",").map((item) => item.trim()).filter(Boolean).map((item) => <span key={item}>{item}</span>)}</div>
          <div className="dossier-auto-note"><Sparkles size={16} /><span><strong>Connected documentation</strong><small>Milestones, decisions and weekly reports remain available as supporting evidence.</small></span></div>
        </aside>
      </section>
    </>
  );
}

function DossierField({ number, label, name, value, onChange, prompt, readOnly = false }: {
  number: string;
  label: string;
  name: string;
  value: string;
  onChange: (value: string) => void;
  prompt: string;
  readOnly?: boolean;
}) {
  return (
    <label className="dossier-field">
      <span className="dossier-field-number">{number}</span>
      <span><strong>{label}</strong><small>{prompt}</small></span>
      <textarea readOnly={readOnly} name={name} value={value} onChange={(event) => onChange(event.target.value)} rows={4} />
    </label>
  );
}

function Showcase({ role }: { role: TeamRole }) {
  const { state, activeProject, updateShowcase } = useTeams();
  const editable = can(role, "manage-projects");
  const showcase = state.showcases.find((item) => item.projectId === activeProject.id) ?? {
    projectId: activeProject.id,
    slug: `project-${activeProject.id}`,
    published: false,
    headline: activeProject.name,
    description: activeProject.summary,
    highlights: []
  };
  const team = state.teams.find((item) => item.id === state.activeTeamId)!;
  const [copied, setCopied] = useState(false);
  const [saved, setSaved] = useState(false);
  const [draft, setDraft] = useState({
    headline: showcase.headline,
    description: showcase.description,
    highlights: showcase.highlights.join("\n"),
    repositoryUrl: showcase.repositoryUrl,
    demoUrl: showcase.demoUrl
  });
  const publicPath = `/showcase/${showcase.slug}`;

  function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!editable) return;
    updateShowcase({
      headline: draft.headline,
      description: draft.description,
      highlights: draft.highlights.split("\n").map((item) => item.trim()).filter(Boolean),
      repositoryUrl: draft.repositoryUrl,
      demoUrl: draft.demoUrl
    });
    setSaved(true);
    window.setTimeout(() => setSaved(false), 1600);
  }

  async function copyLink() {
    await navigator.clipboard.writeText(`${window.location.origin}${publicPath}`);
    setCopied(true);
    window.setTimeout(() => setCopied(false), 1600);
  }

  return (
    <>
      <PageHeading
        eyebrow="Phase 8 · Public proof"
        title="Project showcase"
        description="Publish a credible project page directly from the work, decisions and documentation already inside Nexora."
        actions={showcase.published || editable ? (
          <>
            {showcase.published && (
              <a className="button button-secondary" href={publicPath} target="_blank" rel="noreferrer">
                <ExternalLink size={16} /> Open public page
              </a>
            )}
            {editable && (
              <Button onClick={() => updateShowcase({ published: !showcase.published })}>
                {showcase.published ? <Globe2 size={16} /> : <Sparkles size={16} />}
                {showcase.published ? "Published" : "Publish showcase"}
              </Button>
            )}
          </>
        ) : undefined}
      />

      <section className={`publish-status panel ${showcase.published ? "is-published" : ""}`}>
        <span>{showcase.published ? <Globe2 size={20} /> : <ShieldCheck size={20} />}</span>
        <div><strong>{showcase.published ? "Your showcase is public" : "Your showcase is private"}</strong><small>{showcase.published ? `teams.tonexora.com${publicPath}` : "Review the live preview below, then publish when the story is ready."}</small></div>
        {showcase.published && <button onClick={copyLink}>{copied ? <CheckCheck size={14} /> : <Copy size={14} />}{copied ? "Copied" : "Copy link"}</button>}
      </section>

      <section className="showcase-builder">
        <form className="panel showcase-editor" onSubmit={save}>
          <div className="panel-head"><div><span className="section-kicker">Public content</span><h2>{editable ? "Edit showcase" : "Showcase content"}</h2></div>{editable ? <Pencil size={18} /> : <ShieldCheck size={18} />}</div>
          <label><span>Headline</span><input readOnly={!editable} name="headline" value={draft.headline} onChange={(event) => setDraft((current) => ({ ...current, headline: event.target.value }))} /></label>
          <label><span>Short description</span><textarea readOnly={!editable} name="description" rows={4} value={draft.description} onChange={(event) => setDraft((current) => ({ ...current, description: event.target.value }))} /></label>
          <label><span>Highlights — one per line</span><textarea readOnly={!editable} name="highlights" rows={4} value={draft.highlights} onChange={(event) => setDraft((current) => ({ ...current, highlights: event.target.value }))} /></label>
          <div className="showcase-url-grid">
            <label><span>Repository URL</span><input readOnly={!editable} name="repositoryUrl" type="url" value={draft.repositoryUrl} onChange={(event) => setDraft((current) => ({ ...current, repositoryUrl: event.target.value }))} /></label>
            <label><span>Demo URL</span><input readOnly={!editable} name="demoUrl" type="url" value={draft.demoUrl} onChange={(event) => setDraft((current) => ({ ...current, demoUrl: event.target.value }))} /></label>
          </div>
          {editable && <Button type="submit">{saved ? <CheckCheck size={15} /> : <Check size={15} />}{saved ? "Public content saved" : "Save public content"}</Button>}
        </form>
        <aside className="showcase-preview">
          <div className="showcase-browser-bar"><i /><i /><i /><span>teams.tonexora.com{publicPath}</span></div>
          <div className="showcase-preview-body">
            <span className="showcase-preview-label">STUDENT PROJECT · {team.category.replace("-", " ")}</span>
            <h2>{draft.headline}</h2>
            <p>{draft.description}</p>
            <div>{draft.highlights.split("\n").map((item) => item.trim()).filter(Boolean).map((item) => <span key={item}><CheckCircle2 size={13} />{item}</span>)}</div>
            <footer><strong>{activeProject.name}</strong><small>Built by {team.members.length} students</small></footer>
          </div>
        </aside>
      </section>
    </>
  );
}

function WorkspaceSettings({ role }: { role: TeamRole }) {
  const { state, updateTeam } = useTeams();
  const canManageTeam = can(role, "manage-team");
  const { user } = useAuth();
  const team = state.teams.find((item) => item.id === state.activeTeamId)!;
  const [digest, setDigest] = useState(true);
  const [deadlineAlerts, setDeadlineAlerts] = useState(true);
  const [mentorAccess, setMentorAccess] = useState(false);
  const [preferencesReady, setPreferencesReady] = useState(false);
  const [saved, setSaved] = useState(false);

  useEffect(() => {
    const stored = window.localStorage.getItem("nexora-teams-preferences-v1");
    if (stored) {
      try {
        const preferences = JSON.parse(stored) as {
          digest?: boolean;
          deadlineAlerts?: boolean;
          mentorAccess?: boolean;
        };
        // eslint-disable-next-line react-hooks/set-state-in-effect
        setDigest(preferences.digest ?? true);
        setDeadlineAlerts(preferences.deadlineAlerts ?? true);
        setMentorAccess(preferences.mentorAccess ?? false);
      } catch {
        window.localStorage.removeItem("nexora-teams-preferences-v1");
      }
    }
    setPreferencesReady(true);
  }, []);

  useEffect(() => {
    if (!preferencesReady) return;
    window.localStorage.setItem("nexora-teams-preferences-v1", JSON.stringify({
      digest,
      deadlineAlerts,
      mentorAccess
    }));
  }, [deadlineAlerts, digest, mentorAccess, preferencesReady]);

  function saveWorkspace(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!canManageTeam) return;
    const data = new FormData(event.currentTarget);
    updateTeam({
      name: String(data.get("name")),
      summary: String(data.get("summary")),
      category: String(data.get("category")) as typeof team.category
    });
    setSaved(true);
    window.setTimeout(() => setSaved(false), 1600);
  }

  return (
    <>
      <PageHeading
        eyebrow="Phase 8 · Control"
        title="Workspace settings"
        description="Control team identity, notifications and access without affecting the rest of Nexora."
      />
      <section className="settings-layout">
        <form className="panel settings-panel" onSubmit={saveWorkspace}>
          <div className="panel-head"><div><span className="section-kicker">Team identity</span><h2>Workspace profile</h2></div><Settings size={19} /></div>
          <label><span>Team name</span><input readOnly={!canManageTeam} name="name" defaultValue={team.name} required /></label>
          <label><span>Team summary</span><textarea readOnly={!canManageTeam} name="summary" rows={3} defaultValue={team.summary} required /></label>
          <label><span>Workspace category</span><select disabled={!canManageTeam} name="category" defaultValue={team.category}><option value="college-project">College project</option><option value="competition">Competition</option><option value="hackathon">Hackathon</option><option value="research">Research</option><option value="startup">Student startup</option></select></label>
          {canManageTeam
            ? <Button type="submit">{saved ? <CheckCheck size={15} /> : <Check size={15} />}{saved ? "Workspace saved" : "Save workspace"}</Button>
            : <p className="permission-copy"><ShieldCheck size={15} /> Only the team owner can change workspace identity.</p>}
        </form>
        <div className="panel settings-panel">
          <div className="panel-head"><div><span className="section-kicker">Preferences</span><h2>Notifications & access</h2></div><Bell size={19} /></div>
          <ToggleSetting checked={digest} onChange={setDigest} title="Weekly team digest" copy="Receive a concise summary of progress, blockers and deadlines." />
          <ToggleSetting checked={deadlineAlerts} onChange={setDeadlineAlerts} title="Deadline alerts" copy="Notify task owners before work becomes overdue." />
          <ToggleSetting checked={mentorAccess} onChange={setMentorAccess} title="Mentor internal access" copy="Allow mentors to view private tasks and team discussions." />
        </div>
        <div className="panel settings-panel account-settings">
          <div className="panel-head"><div><span className="section-kicker">Account</span><h2>Signed-in identity</h2></div><ShieldCheck size={19} /></div>
          <div><Avatar name={user?.displayName ?? "Member"} /><span><strong>{user?.displayName}</strong><small>{user?.email}</small></span><Pill tone={user?.demo ? "amber" : "green"}>{user?.demo ? "Preview session" : "Firebase account"}</Pill></div>
          <p>{user?.demo ? "This preview session uses device-local authentication. Production uses the dedicated Nexora Teams Firebase Web App." : "Your account is authenticated through Firebase."}</p>
        </div>
      </section>
    </>
  );
}

function ToggleSetting({ checked, onChange, title, copy }: {
  checked: boolean;
  onChange: (checked: boolean) => void;
  title: string;
  copy: string;
}) {
  return (
    <button className="toggle-setting" onClick={() => onChange(!checked)}>
      <span><strong>{title}</strong><small>{copy}</small></span>
      <i className={checked ? "on" : ""}><b /></i>
    </button>
  );
}

function FormActions({ onClose, label }: { onClose: () => void; label: string }) {
  return (
    <div className="form-actions">
      <Button type="button" variant="secondary" onClick={onClose}>Cancel</Button>
      <Button type="submit">{label}</Button>
    </div>
  );
}

function CreateTaskModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { createTask, state, activeProject } = useTeams();
  const activeTeam = state.teams.find((team) => team.id === state.activeTeamId)!;
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    createTask({
      title: String(data.get("title")),
      description: String(data.get("description")),
      priority: String(data.get("priority")) as TaskPriority,
      ownerId: String(data.get("ownerId") || "") || undefined,
      dueDate: String(data.get("dueDate") || "") || undefined,
      milestoneId: String(data.get("milestoneId") || "") || undefined
    });
    onClose();
  }
  return (
    <Modal open={open} onClose={onClose} title="Add a task" description={`Create work inside ${activeProject.name}.`}>
      <form className="form" onSubmit={submit}>
        <label className="field field-full"><span>Task title</span><input name="title" required minLength={3} placeholder="What needs to be done?" /></label>
        <label className="field field-full"><span>Description</span><textarea name="description" rows={3} placeholder="Add context, expected output or a definition of done." /></label>
        <label className="field"><span>Owner</span><select name="ownerId"><option value="">Unassigned</option>{activeTeam.members.map((member) => <option value={member.uid} key={member.uid}>{member.displayName}</option>)}</select></label>
        <label className="field"><span>Priority</span><select name="priority" defaultValue="medium"><option>low</option><option>medium</option><option>high</option><option>urgent</option></select></label>
        <label className="field"><span>Milestone</span><select name="milestoneId"><option value="">No milestone</option>{activeProject.milestones.map((milestone) => <option value={milestone.id} key={milestone.id}>{milestone.title}</option>)}</select></label>
        <label className="field"><span>Due date</span><input type="date" name="dueDate" /></label>
        <FormActions onClose={onClose} label="Create task" />
      </form>
    </Modal>
  );
}

function CreateProjectModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { createProject } = useTeams();
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    createProject({
      name: String(data.get("name")),
      summary: String(data.get("summary")),
      startDate: String(data.get("startDate")),
      deadline: String(data.get("deadline"))
    });
    onClose();
  }
  return (
    <Modal open={open} onClose={onClose} title="Create a project" description="Give the team a shared outcome, timeline and delivery space.">
      <form className="form" onSubmit={submit}>
        <label className="field field-full"><span>Project name</span><input name="name" required minLength={3} placeholder="e.g. National Hackathon submission" /></label>
        <label className="field field-full"><span>Outcome</span><textarea name="summary" rows={3} required minLength={12} placeholder="What does a successful project deliver?" /></label>
        <label className="field"><span>Start date</span><input type="date" name="startDate" required /></label>
        <label className="field"><span>Deadline</span><input type="date" name="deadline" required /></label>
        <FormActions onClose={onClose} label="Create project" />
      </form>
    </Modal>
  );
}

function CreateMeetingModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { createMeeting } = useTeams();
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    createMeeting({
      title: String(data.get("title")),
      scheduledAt: new Date(String(data.get("scheduledAt"))).toISOString(),
      durationMinutes: Number(data.get("durationMinutes")),
      agenda: String(data.get("agenda")).split("\n").map((item) => item.trim()).filter(Boolean)
    });
    onClose();
  }
  return (
    <Modal open={open} onClose={onClose} title="Schedule a meeting" description="Start with an agenda so the meeting produces decisions and action items.">
      <form className="form" onSubmit={submit}>
        <label className="field field-full"><span>Meeting title</span><input name="title" required minLength={3} placeholder="e.g. Prototype readiness review" /></label>
        <label className="field"><span>Date and time</span><input name="scheduledAt" type="datetime-local" required /></label>
        <label className="field"><span>Duration</span><select name="durationMinutes" defaultValue="30"><option value="15">15 minutes</option><option value="30">30 minutes</option><option value="45">45 minutes</option><option value="60">60 minutes</option></select></label>
        <label className="field field-full"><span>Agenda — one item per line</span><textarea name="agenda" rows={4} required placeholder={"Progress since last meeting\nCurrent blockers\nDecisions needed"} /></label>
        <FormActions onClose={onClose} label="Schedule meeting" />
      </form>
    </Modal>
  );
}

function CreateResourceModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { createResource } = useTeams();
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    createResource({
      title: String(data.get("title")),
      description: String(data.get("description")),
      type: String(data.get("type")) as ResourceType,
      url: String(data.get("url")),
      category: String(data.get("category"))
    });
    onClose();
  }
  return (
    <Modal open={open} onClose={onClose} title="Add a resource" description="Save a reliable team link with enough context to find it later.">
      <form className="form" onSubmit={submit}>
        <label className="field field-full"><span>Title</span><input name="title" required placeholder="e.g. Final pitch deck" /></label>
        <label className="field field-full"><span>URL</span><input name="url" type="url" required placeholder="https://" /></label>
        <label className="field"><span>Type</span><select name="type" defaultValue="link"><option>link</option><option>file</option><option>repository</option><option>design</option><option>document</option></select></label>
        <label className="field"><span>Category</span><input name="category" required placeholder="e.g. Submission" /></label>
        <label className="field field-full"><span>Description</span><textarea name="description" rows={3} placeholder="What this is and when the team should use it." /></label>
        <FormActions onClose={onClose} label="Add resource" />
      </form>
    </Modal>
  );
}

function InviteModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { inviteMember } = useTeams();
  const [inviteLink, setInviteLink] = useState("");
  const [invitedEmail, setInvitedEmail] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");
  const [copied, setCopied] = useState(false);

  function close() {
    setInviteLink("");
    setInvitedEmail("");
    setSubmitting(false);
    setError("");
    setCopied(false);
    onClose();
  }

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    const email = String(data.get("email"));
    setSubmitting(true);
    setError("");
    try {
      const invitation = await inviteMember({
        email,
        role: String(data.get("role")) as Exclude<TeamRole, "owner">,
        responsibility: String(data.get("responsibility"))
      });
      setInvitedEmail(email);
      setInviteLink(
        `${window.location.origin}/invite/${encodeURIComponent(invitation.invitationId)}?token=${encodeURIComponent(invitation.token)}`
      );
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "The invitation could not be created.");
    } finally {
      setSubmitting(false);
    }
  }

  async function copyLink() {
    await navigator.clipboard.writeText(inviteLink);
    setCopied(true);
    window.setTimeout(() => setCopied(false), 1800);
  }

  return (
    <Modal open={open} onClose={close} title="Invite a teammate" description="Invites are private, role-aware and expire after seven days.">
      {inviteLink ? (
        <div className="invite-success">
          <span><CheckCircle2 size={22} /></span>
          <div>
            <strong>Invitation created for {invitedEmail}</strong>
            <p>Copy and share this private link directly with the teammate. For security, it is only shown now.</p>
          </div>
          <label>
            <span>Acceptance link</span>
            <div><input readOnly value={inviteLink} onFocus={(event) => event.currentTarget.select()} /><button type="button" onClick={copyLink}>{copied ? <CheckCheck size={15} /> : <Copy size={15} />}{copied ? "Copied" : "Copy"}</button></div>
          </label>
          <div className="role-note"><ShieldCheck size={17} /><span><strong>Send it only to the invited person</strong><small>The link contains a single-use token and must not be posted publicly.</small></span></div>
          <div className="form-actions"><Button type="button" onClick={close}>Done</Button></div>
        </div>
      ) : (
        <form className="form" onSubmit={submit}>
          <label className="field field-full"><span>Email address</span><input name="email" type="email" required placeholder="teammate@college.edu" /></label>
          <label className="field"><span>Role</span><select name="role" defaultValue="member"><option value="member">Member</option><option value="admin">Admin</option><option value="mentor">Mentor</option></select></label>
          <label className="field"><span>Responsibility</span><input name="responsibility" required minLength={2} placeholder="e.g. Frontend and demo" /></label>
          <div className="role-note field-full"><ShieldCheck size={17} /><span><strong>Invite-only workspace</strong><small>This person can only access the team after accepting with the invited email.</small></span></div>
          {error && <div className="form-error field-full" role="alert">{error}</div>}
          <div className="form-actions">
            <Button type="button" variant="secondary" onClick={close}>Cancel</Button>
            <Button type="submit" disabled={submitting}>{submitting ? "Creating invitation…" : "Create invitation"}</Button>
          </div>
        </form>
      )}
    </Modal>
  );
}

function FinanceModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { addFinance, state } = useTeams();
  const team = state.teams.find((item) => item.id === state.activeTeamId)!;

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    const kind = String(data.get("kind")) as "expense" | "contribution";
    const paidBy = String(data.get("paidBy"));
    addFinance({
      title: String(data.get("title")),
      amount: Number(data.get("amount")),
      paidBy,
      participantIds: kind === "contribution" ? [paidBy] : team.members.map((member) => member.uid),
      category: String(data.get("category")),
      kind
    });
    onClose();
  }

  return (
    <Modal open={open} onClose={onClose} title="Record team money" description="Add an expense or contribution without moving any money.">
      <form className="form" onSubmit={submit}>
        <label className="field"><span>Transaction type</span><select name="kind" defaultValue="expense"><option value="expense">Team expense</option><option value="contribution">Contribution</option></select></label>
        <label className="field"><span>Amount</span><input name="amount" type="number" required min="1" step="1" placeholder="₹ 0" /></label>
        <label className="field field-full"><span>Title</span><input name="title" required minLength={3} placeholder="e.g. Components for prototype" /></label>
        <label className="field"><span>Paid by</span><select name="paidBy">{team.members.map((member) => <option value={member.uid} key={member.uid}>{member.displayName}</option>)}</select></label>
        <label className="field"><span>Category</span><select name="category" defaultValue="Hardware"><option>Hardware</option><option>Software</option><option>Registration</option><option>Travel</option><option>Prototype</option><option>Contribution</option><option>Other</option></select></label>
        <div className="role-note field-full"><ReceiptIndianRupee size={17} /><span><strong>Equal split by default</strong><small>Expenses are divided across all team members and can be settled later.</small></span></div>
        <FormActions onClose={onClose} label="Record transaction" />
      </form>
    </Modal>
  );
}

function FeedbackModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { addFeedback, state } = useTeams();

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    addFeedback({
      topic: String(data.get("topic")),
      body: String(data.get("body")),
      priority: String(data.get("priority")) as "suggestion" | "important" | "blocking"
    });
    onClose();
  }

  return (
    <Modal open={open} onClose={onClose} title="Add mentor feedback" description="Capture guidance as a visible item the team can resolve.">
      <form className="form" onSubmit={submit}>
        <label className="field field-full"><span>Feedback topic</span><input name="topic" required minLength={3} placeholder="e.g. Technical validation" /></label>
        <label className="field field-full"><span>Feedback</span><textarea name="body" rows={5} required minLength={10} placeholder="What should the team reconsider, prove or improve?" /></label>
        <label className="field"><span>Priority</span><select name="priority" defaultValue="suggestion"><option value="suggestion">Suggestion</option><option value="important">Important</option><option value="blocking">Blocking</option></select></label>
        <div className="role-note"><GraduationCap size={17} /><span><strong>Attribution is preserved</strong><small>This feedback will be recorded as {state.currentUser.displayName}.</small></span></div>
        <FormActions onClose={onClose} label="Add feedback" />
      </form>
    </Modal>
  );
}
