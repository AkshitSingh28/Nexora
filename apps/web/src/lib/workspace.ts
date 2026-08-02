"use client";

import { useEffect, useState } from "react";
import { doc, onSnapshot, serverTimestamp, setDoc } from "firebase/firestore";
import type { User } from "firebase/auth";
import { db } from "@/lib/firebase/client";

export type NexoraWorkspace = "student" | "organizer";

export type WorkspacePreferences = {
  accountModes: NexoraWorkspace[];
  primaryWorkspace: NexoraWorkspace | null;
  lastActiveWorkspace: NexoraWorkspace | null;
};

export function accountModesFrom(value: unknown): NexoraWorkspace[] {
  if (!Array.isArray(value)) return [];
  return [...new Set(value.filter((item): item is NexoraWorkspace => item === "student" || item === "organizer"))];
}

function workspaceFrom(value: unknown): NexoraWorkspace | null {
  return value === "student" || value === "organizer" ? value : null;
}

export function useWorkspacePreferences(user: User | null) {
  const [preferences, setPreferences] = useState<WorkspacePreferences | null>(null);
  const [loading, setLoading] = useState(Boolean(user));

  useEffect(() => {
    if (!user) {
      setPreferences(null);
      setLoading(false);
      return;
    }
    setLoading(true);
    return onSnapshot(doc(db, "users", user.uid), (snapshot) => {
      const data = snapshot.data() || {};
      setPreferences({
        accountModes: accountModesFrom(data.accountModes),
        primaryWorkspace: workspaceFrom(data.primaryWorkspace),
        lastActiveWorkspace: workspaceFrom(data.lastActiveWorkspace),
      });
      setLoading(false);
    });
  }, [user]);

  return { preferences, loading };
}

export async function saveWorkspacePreferences(
  uid: string,
  accountModes: NexoraWorkspace[],
  primaryWorkspace: NexoraWorkspace,
) {
  const modes = accountModesFrom(accountModes);
  if (!modes.length || !modes.includes(primaryWorkspace)) throw new Error("invalid_workspace_preferences");
  await setDoc(doc(db, "users", uid), {
    accountModes: modes,
    primaryWorkspace,
    lastActiveWorkspace: primaryWorkspace,
    updatedAt: serverTimestamp(),
  }, { merge: true });
}

export async function markLastActiveWorkspace(uid: string, workspace: NexoraWorkspace) {
  await setDoc(doc(db, "users", uid), { lastActiveWorkspace: workspace, updatedAt: serverTimestamp() }, { merge: true });
}
