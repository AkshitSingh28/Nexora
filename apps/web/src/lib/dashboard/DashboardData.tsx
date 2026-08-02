"use client";

// Subscribes to the signed-in user's dashboard data (profile + saved bookmarks +
// tracked applications + notifications) via Firestore onSnapshot, replacing the
// imperative subscribeUserData() in v2-dashboard.js. Provided once by the
// dashboard layout so every page shares the same live data.
import { createContext, useContext, useEffect, useRef, useState, type ReactNode } from "react";
import { collection, doc, onSnapshot } from "firebase/firestore";
import { db } from "@/lib/firebase/client";
import { useAuth } from "@/lib/auth-context";

// One-time welcome email, sent the first time a verified user loads the dashboard.
// The Cloud Function is idempotent (users/{uid}.welcomeEmailSentAt) and best-effort,
// so this fire-and-forget call never blocks or breaks the UI.
const WELCOME_EMAIL_URL =
  "https://us-central1-link-app-99ebd.cloudfunctions.net/sendWelcomeEmail";

export type DashUser = { id: string; [key: string]: unknown };
export type Application = {
  id: string;
  title?: string;
  organizer?: string;
  status?: string;
  notes?: string;
  deadline?: string;
  category?: string;
  logo?: string;
  source?: string;
  sourceLabel?: string;
  campusEventId?: string;
  eventStatus?: string;
  lockedBySystem?: boolean;
  website?: string;
  [key: string]: unknown;
};
export type Notification = {
  id: string;
  type?: string;
  status?: string;
  title?: string;
  body?: string;
  [key: string]: unknown;
};

type DashboardDataValue = {
  profile: Record<string, unknown> | null;
  saved: DashUser[];
  applications: Application[];
  notifications: Notification[];
  loading: boolean;
};

const DashboardDataContext = createContext<DashboardDataValue>({
  profile: null,
  saved: [],
  applications: [],
  notifications: [],
  loading: true,
});

export function DashboardDataProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [profile, setProfile] = useState<Record<string, unknown> | null>(null);
  const [saved, setSaved] = useState<DashUser[]>([]);
  const [applications, setApplications] = useState<Application[]>([]);
  const [notifications, setNotifications] = useState<Notification[]>([]);
  const [loading, setLoading] = useState(true);
  const welcomeTried = useRef(false);

  useEffect(() => {
    if (!user) {
      setProfile(null);
      setSaved([]);
      setApplications([]);
      setNotifications([]);
      return;
    }
    const uid = user.uid;
    const unsubs = [
      onSnapshot(doc(db, "users", uid), (snap) => {
        setProfile(snap.exists() ? (snap.data() as Record<string, unknown>) : {});
        setLoading(false);
      }),
      onSnapshot(collection(db, "users", uid, "saved_opportunities"), (snap) => {
        setSaved(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
      }),
      onSnapshot(collection(db, "users", uid, "applications"), (snap) => {
        setApplications(snap.docs.map((d) => ({ id: d.id, ...(d.data() as object) }) as Application));
      }),
      onSnapshot(collection(db, "users", uid, "notifications"), (snap) => {
        setNotifications(snap.docs.map((d) => ({ id: d.id, ...(d.data() as object) }) as Notification));
      }),
    ];
    return () => unsubs.forEach((u) => u());
  }, [user]);

  // Fire the welcome email once, the first time a verified user's profile has loaded
  // without a welcomeEmailSentAt marker. Fire-and-forget; failures are swallowed.
  useEffect(() => {
    if (welcomeTried.current) return;
    if (!user || !user.emailVerified || profile === null) return;
    if (profile.welcomeEmailSentAt) return;
    welcomeTried.current = true;
    user
      .getIdToken()
      .then((token) =>
        fetch(WELCOME_EMAIL_URL, { method: "POST", headers: { Authorization: `Bearer ${token}` } }),
      )
      .catch(() => {});
  }, [user, profile]);

  return (
    <DashboardDataContext.Provider value={{ profile, saved, applications, notifications, loading }}>
      {children}
    </DashboardDataContext.Provider>
  );
}

export function useDashboardData() {
  return useContext(DashboardDataContext);
}
