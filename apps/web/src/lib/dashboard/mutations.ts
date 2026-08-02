// Firestore writes for the dashboard, ported from v2-dashboard.js. All paths are
// under users/{uid} and gated by Firestore security rules.
import { addDoc, collection, deleteDoc, doc, serverTimestamp, setDoc } from "firebase/firestore";
import { db } from "@/lib/firebase/client";

// Adds a tracker application with an auto id (ported from createApplicationFromDialog).
export async function createApplication(uid: string, data: Record<string, unknown>) {
  await addDoc(collection(db, "users", uid, "applications"), {
    ...data,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
}

export async function updateApplicationStatus(uid: string, id: string, status: string) {
  await setDoc(
    doc(db, "users", uid, "applications", id),
    { status, updatedAt: serverTimestamp() },
    { merge: true },
  );
}

export async function deleteApplication(uid: string, id: string) {
  await deleteDoc(doc(db, "users", uid, "applications", id));
}

export async function addApplication(
  uid: string,
  id: string,
  data: Record<string, unknown>,
) {
  await setDoc(
    doc(db, "users", uid, "applications", id),
    { ...data, createdAt: serverTimestamp(), updatedAt: serverTimestamp() },
    { merge: true },
  );
}

export async function deleteNotification(uid: string, id: string) {
  await deleteDoc(doc(db, "users", uid, "notifications", id));
}

// Writes a notification (ported from createNotification in v2-dashboard.js).
export async function createNotification(
  uid: string,
  title: string,
  body: string,
  extras: { type?: string; targetType?: string; targetId?: string } = {},
) {
  try {
    await addDoc(collection(db, "users", uid, "notifications"), {
      title: title.slice(0, 120),
      body: body.slice(0, 500),
      type: (extras.type || "Update").slice(0, 40),
      status: "new",
      targetType: (extras.targetType || "").slice(0, 40),
      targetId: (extras.targetId || "").slice(0, 160),
      createdAt: serverTimestamp(),
    });
  } catch (err) {
    console.warn("Notification not written", err);
  }
}

export async function markNotificationRead(uid: string, id: string) {
  await setDoc(doc(db, "users", uid, "notifications", id), { status: "read" }, { merge: true });
}

// Queues a Gmail Auto Tracker command for the backend function
// (handleGmailAutoTrackerCommand) to process. Rules require exactly these three
// keys with status 'queued'. Note: connecting is app-only (startGmailAutoTracker
// blocks non-app sources); the web can only scan-now or disconnect an existing link.
export async function queueGmailCommand(uid: string, type: "scanNow" | "disconnect") {
  await addDoc(collection(db, "users", uid, "gmail_commands"), {
    type,
    status: "queued",
    createdAt: serverTimestamp(),
  });
}

export async function savePreferences(uid: string, prefs: Record<string, boolean>) {
  await setDoc(doc(db, "users", uid), { notificationPrefs: prefs, updatedAt: serverTimestamp() }, { merge: true });
}

export async function removeSaved(uid: string, id: string) {
  await deleteDoc(doc(db, "users", uid, "saved_opportunities", id));
}

export async function saveOpportunity(uid: string, id: string, data: Record<string, unknown>) {
  await setDoc(
    doc(db, "users", uid, "saved_opportunities", id),
    { ...data, opportunityId: id, savedAt: serverTimestamp() },
    { merge: true },
  );
}

export async function saveProfile(uid: string, data: Record<string, unknown>) {
  await setDoc(doc(db, "users", uid), { ...data, updatedAt: serverTimestamp() }, { merge: true });
}

// Prepends an item to a capped profile array (projects/achievements), ported from
// addProjectFromDialog / addAchievementFromDialog.
export async function prependProfileItem(
  uid: string,
  key: "projects" | "achievements",
  item: Record<string, unknown>,
  existing: Record<string, unknown>[],
  cap: number,
) {
  const next = [{ ...item, addedAt: new Date().toISOString() }, ...existing].slice(0, cap);
  await setDoc(doc(db, "users", uid), { [key]: next, updatedAt: serverTimestamp() }, { merge: true });
}

export async function setProfileArray(uid: string, key: string, arr: unknown[]) {
  await setDoc(doc(db, "users", uid), { [key]: arr, updatedAt: serverTimestamp() }, { merge: true });
}

// Posts a gig to the freelance_jobs collection (ported from createOpportunity/gig flow).
export async function postFreelanceJob(uid: string, data: Record<string, unknown>) {
  await addDoc(collection(db, "freelance_jobs"), {
    ...data,
    postedByUid: uid,
    status: "open",
    createdAt: serverTimestamp(),
  });
}

export async function requestAccountDeletion(uid: string, email: string) {
  await setDoc(doc(db, "deletion_requests", uid), {
    uid,
    email,
    requestedAt: serverTimestamp(),
    status: "requested",
  });
}
