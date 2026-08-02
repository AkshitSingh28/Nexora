import type { TeamsSnapshot } from "@/domain/models";

export const demoSnapshot: TeamsSnapshot = {
  currentUser: {
    uid: "u-akshit",
    displayName: "Akshit",
    email: "akshit@example.com",
    title: "Team lead · Product",
    timezone: "Asia/Kolkata",
    createdAt: "2026-07-01T09:00:00.000Z"
  },
  activeTeamId: "team-aero",
  teams: [
    {
      id: "team-aero",
      name: "AeroSense",
      summary: "Low-cost air-quality intelligence for classrooms and campuses.",
      category: "competition",
      ownerId: "u-akshit",
      inviteCode: "AERO-26",
      createdAt: "2026-07-02T09:00:00.000Z",
      members: [
        {
          uid: "u-akshit",
          displayName: "Akshit",
          email: "akshit@example.com",
          role: "owner",
          responsibility: "Product, pitch and team coordination",
          presence: "online",
          joinedAt: "2026-07-02T09:00:00.000Z"
        },
        {
          uid: "u-riya",
          displayName: "Riya",
          email: "riya@example.com",
          role: "admin",
          responsibility: "ML model and data pipeline",
          presence: "online",
          joinedAt: "2026-07-03T09:00:00.000Z"
        },
        {
          uid: "u-karan",
          displayName: "Karan",
          email: "karan@example.com",
          role: "member",
          responsibility: "Hardware and embedded systems",
          presence: "away",
          joinedAt: "2026-07-03T09:00:00.000Z"
        },
        {
          uid: "u-meera",
          displayName: "Meera",
          email: "meera@example.com",
          role: "member",
          responsibility: "Research and visual design",
          presence: "offline",
          joinedAt: "2026-07-04T09:00:00.000Z"
        }
      ]
    }
  ],
  invitations: [
    {
      id: "invite-1",
      teamId: "team-aero",
      email: "prof.sharma@example.edu",
      role: "mentor",
      responsibility: "Technical mentor",
      status: "pending",
      invitedBy: "u-akshit",
      createdAt: "2026-07-27T10:00:00.000Z",
      expiresAt: "2026-08-03T10:00:00.000Z"
    }
  ],
  projects: [
    {
      id: "project-1",
      teamId: "team-aero",
      name: "Smart Campus Air Monitor",
      summary: "Build and demonstrate a sensor network with actionable indoor air-quality insights.",
      status: "active",
      startDate: "2026-07-05",
      deadline: "2026-08-18",
      progress: 58,
      milestones: [
        {
          id: "milestone-1",
          projectId: "project-1",
          title: "Functional prototype",
          description: "Sensors reporting stable readings to the dashboard.",
          dueDate: "2026-08-02",
          status: "active",
          progress: 72
        },
        {
          id: "milestone-2",
          projectId: "project-1",
          title: "Field validation",
          description: "Run a classroom pilot and validate readings.",
          dueDate: "2026-08-10",
          status: "not-started",
          progress: 15
        },
        {
          id: "milestone-3",
          projectId: "project-1",
          title: "Final submission",
          description: "Demo video, report and pitch deck ready.",
          dueDate: "2026-08-18",
          status: "not-started",
          progress: 5
        }
      ],
      tasks: [
        {
          id: "task-1",
          projectId: "project-1",
          milestoneId: "milestone-1",
          title: "Calibrate PM2.5 sensors",
          description: "Compare three units against the reference monitor.",
          status: "in-progress",
          priority: "urgent",
          ownerId: "u-karan",
          dueDate: "2026-07-31",
          labels: ["hardware"],
          commentCount: 3,
          attachmentCount: 1,
          createdAt: "2026-07-21T10:00:00.000Z",
          updatedAt: "2026-07-29T06:30:00.000Z"
        },
        {
          id: "task-2",
          projectId: "project-1",
          milestoneId: "milestone-1",
          title: "Train anomaly detection model",
          description: "Flag sustained unsafe conditions and sensor drift.",
          status: "review",
          priority: "high",
          ownerId: "u-riya",
          dueDate: "2026-08-01",
          labels: ["ml", "backend"],
          commentCount: 5,
          attachmentCount: 2,
          createdAt: "2026-07-20T10:00:00.000Z",
          updatedAt: "2026-07-28T15:00:00.000Z"
        },
        {
          id: "task-3",
          projectId: "project-1",
          milestoneId: "milestone-2",
          title: "Prepare pilot consent form",
          description: "One-page explanation for the participating classroom.",
          status: "backlog",
          priority: "medium",
          ownerId: "u-meera",
          dueDate: "2026-08-03",
          labels: ["research"],
          commentCount: 0,
          attachmentCount: 0,
          createdAt: "2026-07-25T10:00:00.000Z",
          updatedAt: "2026-07-25T10:00:00.000Z"
        },
        {
          id: "task-4",
          projectId: "project-1",
          milestoneId: "milestone-1",
          title: "Dashboard responsive layout",
          description: "Finish the live readings and alerts views.",
          status: "done",
          priority: "high",
          ownerId: "u-akshit",
          dueDate: "2026-07-27",
          labels: ["product"],
          commentCount: 2,
          attachmentCount: 0,
          createdAt: "2026-07-18T10:00:00.000Z",
          updatedAt: "2026-07-27T17:20:00.000Z"
        }
      ]
    }
  ],
  meetings: [
    {
      id: "meeting-1",
      teamId: "team-aero",
      projectId: "project-1",
      title: "Prototype readiness review",
      agenda: ["Sensor calibration", "Model status", "Pilot blockers"],
      notes: "Calibration variance is now within 8%. Keep the pilot to one classroom before expanding.",
      scheduledAt: "2026-07-30T12:30:00.000Z",
      durationMinutes: 45,
      status: "scheduled",
      attendeeIds: ["u-akshit", "u-riya", "u-karan", "u-meera"],
      decisions: [
        {
          id: "decision-1",
          meetingId: "meeting-1",
          summary: "Use Wi-Fi instead of LoRa for the first pilot.",
          rationale: "Faster implementation and reliable campus coverage.",
          decidedBy: ["u-akshit", "u-karan"],
          createdAt: "2026-07-28T12:00:00.000Z"
        }
      ],
      actionItems: [
        {
          id: "action-1",
          meetingId: "meeting-1",
          title: "Confirm classroom availability",
          ownerId: "u-meera",
          dueDate: "2026-08-01"
        }
      ]
    },
    {
      id: "meeting-2",
      teamId: "team-aero",
      projectId: "project-1",
      title: "Weekly team sync",
      agenda: ["Progress", "Blockers", "Next week"],
      notes: "All owners confirmed their deliverables. Sensor casing is the only dependency at risk.",
      scheduledAt: "2026-07-25T11:30:00.000Z",
      durationMinutes: 30,
      status: "completed",
      attendeeIds: ["u-akshit", "u-riya", "u-karan"],
      decisions: [],
      actionItems: []
    }
  ],
  resources: [
    {
      id: "resource-1",
      teamId: "team-aero",
      projectId: "project-1",
      title: "Firmware repository",
      description: "ESP32 firmware and sensor drivers.",
      type: "repository",
      url: "https://github.com/example/aerosense-firmware",
      category: "Engineering",
      ownerId: "u-karan",
      createdAt: "2026-07-12T10:00:00.000Z"
    },
    {
      id: "resource-2",
      teamId: "team-aero",
      projectId: "project-1",
      title: "Competition brief",
      description: "Rules, judging criteria and submission requirements.",
      type: "document",
      url: "https://example.com/competition-brief",
      category: "Submission",
      ownerId: "u-akshit",
      createdAt: "2026-07-06T10:00:00.000Z"
    },
    {
      id: "resource-3",
      teamId: "team-aero",
      projectId: "project-1",
      title: "Product mockups",
      description: "Current dashboard and mobile alert flows.",
      type: "design",
      url: "https://example.com/aerosense-design",
      category: "Design",
      ownerId: "u-meera",
      createdAt: "2026-07-18T10:00:00.000Z"
    }
  ],
  comments: [
    {
      id: "comment-1",
      targetType: "task",
      targetId: "task-2",
      authorId: "u-akshit",
      body: "The validation plot looks solid. Please add false-positive rate.",
      createdAt: "2026-07-28T15:15:00.000Z"
    }
  ],
  conversations: [
    {
      id: "conv-general",
      teamId: "team-aero",
      kind: "channel",
      name: "general",
      description: "Announcements and team-wide coordination",
      participantIds: ["u-akshit", "u-riya", "u-karan", "u-meera"],
      unreadCount: 2,
      lastMessageAt: "2026-07-29T07:40:00.000Z"
    },
    {
      id: "conv-build",
      teamId: "team-aero",
      kind: "channel",
      name: "prototype-build",
      description: "Hardware and ML implementation",
      participantIds: ["u-akshit", "u-riya", "u-karan"],
      unreadCount: 0,
      lastMessageAt: "2026-07-29T06:30:00.000Z"
    }
  ],
  messages: [
    {
      id: "msg-1",
      conversationId: "conv-general",
      authorId: "u-riya",
      body: "The anomaly model is ready for review. I linked the evaluation notebook to task #12.",
      createdAt: "2026-07-29T06:45:00.000Z",
      reactions: { "🔥": ["u-akshit"], "✅": ["u-karan"] }
    },
    {
      id: "msg-2",
      conversationId: "conv-general",
      authorId: "u-karan",
      body: "Great. I will upload tonight’s calibration run after the lab closes.",
      createdAt: "2026-07-29T07:10:00.000Z",
      reactions: {}
    },
    {
      id: "msg-3",
      conversationId: "conv-general",
      authorId: "u-akshit",
      body: "Please add any pilot blockers before tomorrow’s review so decisions do not get lost in chat.",
      createdAt: "2026-07-29T07:40:00.000Z",
      reactions: { "👍": ["u-riya", "u-meera"] }
    }
  ],
  notifications: [
    {
      id: "notification-1",
      uid: "u-akshit",
      kind: "deadline",
      title: "Prototype milestone due soon",
      body: "Functional prototype is due in 4 days.",
      href: "#projects",
      read: false,
      important: true,
      createdAt: "2026-07-29T05:30:00.000Z"
    },
    {
      id: "notification-2",
      uid: "u-akshit",
      kind: "message",
      title: "2 unread messages in #general",
      body: "Riya shared a model update.",
      href: "#messages",
      read: false,
      important: false,
      createdAt: "2026-07-29T07:45:00.000Z"
    }
  ],
  finances: [
    {
      id: "finance-1",
      teamId: "team-aero",
      projectId: "project-1",
      kind: "expense",
      title: "PM2.5 sensors and breakout boards",
      amount: 4860,
      paidBy: "u-karan",
      participantIds: ["u-akshit", "u-riya", "u-karan", "u-meera"],
      category: "Hardware",
      status: "open",
      createdAt: "2026-07-23T10:00:00.000Z"
    },
    {
      id: "finance-2",
      teamId: "team-aero",
      projectId: "project-1",
      kind: "expense",
      title: "Prototype casing and printing",
      amount: 1280,
      paidBy: "u-meera",
      participantIds: ["u-akshit", "u-riya", "u-karan", "u-meera"],
      category: "Prototype",
      status: "settled",
      createdAt: "2026-07-19T10:00:00.000Z",
      settledAt: "2026-07-26T10:00:00.000Z"
    },
    {
      id: "finance-3",
      teamId: "team-aero",
      projectId: "project-1",
      kind: "contribution",
      title: "Competition registration pool",
      amount: 2000,
      paidBy: "u-akshit",
      participantIds: ["u-akshit"],
      category: "Contribution",
      status: "settled",
      createdAt: "2026-07-10T10:00:00.000Z",
      settledAt: "2026-07-10T10:00:00.000Z"
    }
  ],
  feedback: [
    {
      id: "feedback-1",
      teamId: "team-aero",
      projectId: "project-1",
      mentorId: "u-mentor-sharma",
      topic: "Validation strategy",
      body: "Show how the sensor behaves across three classroom conditions. A single clean demo will not prove reliability.",
      priority: "important",
      status: "open",
      createdAt: "2026-07-28T08:30:00.000Z"
    },
    {
      id: "feedback-2",
      teamId: "team-aero",
      projectId: "project-1",
      mentorId: "u-mentor-sharma",
      topic: "Pitch narrative",
      body: "Lead with student health and lost classroom focus before explaining the sensor network.",
      priority: "suggestion",
      status: "resolved",
      createdAt: "2026-07-20T08:30:00.000Z",
      resolvedAt: "2026-07-24T12:00:00.000Z"
    }
  ],
  weeklyReports: [
    {
      id: "report-1",
      teamId: "team-aero",
      projectId: "project-1",
      weekStart: "2026-07-20",
      weekEnd: "2026-07-26",
      summary: "The team moved from separate sensor and dashboard prototypes to the first integrated classroom monitor.",
      wins: [
        "Connected three sensors to the live dashboard",
        "Reduced calibration variance to under 10%",
        "Completed the responsive readings view"
      ],
      blockers: ["Final casing dimensions are still waiting on lab access"],
      nextSteps: [
        "Complete calibration run",
        "Validate anomaly model",
        "Confirm pilot classroom"
      ],
      generatedBy: "assistant",
      createdAt: "2026-07-27T07:00:00.000Z"
    }
  ],
  dossiers: [
    {
      projectId: "project-1",
      problem: "Classrooms often experience unhealthy air without students or faculty knowing when ventilation is needed.",
      solution: "A low-cost sensor network that turns raw air-quality readings into simple, timely classroom actions.",
      implementation: "ESP32 sensor nodes stream calibrated PM2.5 and environmental readings to a web dashboard with anomaly alerts.",
      impact: "A single dashboard can help a campus identify persistent air-quality issues and act before they affect student health and focus.",
      technologies: ["ESP32", "Next.js", "Firebase", "Python", "TensorFlow"],
      updatedAt: "2026-07-29T09:00:00.000Z"
    }
  ],
  showcases: [
    {
      projectId: "project-1",
      slug: "aerosense",
      published: false,
      headline: "Cleaner classrooms, one signal at a time.",
      description: "AeroSense helps campuses detect unhealthy classroom air and respond before it disrupts student health and focus.",
      highlights: [
        "Three-node working prototype",
        "Real-time anomaly detection",
        "Designed for low-cost campus deployment"
      ],
      repositoryUrl: "https://github.com/example/aerosense",
      demoUrl: "https://example.com/aerosense"
    }
  ],
  activity: [
    {
      id: "activity-1",
      teamId: "team-aero",
      actorId: "u-riya",
      kind: "task",
      text: "moved “Train anomaly detection model” to review",
      createdAt: "2026-07-29T08:20:00.000Z"
    },
    {
      id: "activity-2",
      teamId: "team-aero",
      actorId: "u-karan",
      kind: "finance",
      text: "recorded ₹4,860 for sensors and breakout boards",
      createdAt: "2026-07-29T07:40:00.000Z"
    },
    {
      id: "activity-3",
      teamId: "team-aero",
      actorId: "u-akshit",
      kind: "meeting",
      text: "scheduled the prototype readiness review",
      createdAt: "2026-07-28T14:10:00.000Z"
    }
  ]
};
