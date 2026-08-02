"use client";

// Auth context: exposes the current Firebase user + verification-aware helpers,
// porting the behavior from the legacy auth.js (email verification gating,
// ?next= redirect allowlist, provider sign-in, password reset).
import {
  createContext,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import {
  GithubAuthProvider,
  GoogleAuthProvider,
  createUserWithEmailAndPassword,
  onAuthStateChanged,
  sendEmailVerification,
  sendPasswordResetEmail,
  signInWithEmailAndPassword,
  signInWithPopup,
  signOut,
  updateProfile,
  type User,
} from "firebase/auth";
import { doc, getDoc, serverTimestamp, setDoc } from "firebase/firestore";
import { auth, db } from "@/lib/firebase/client";
import { accountModesFrom } from "@/lib/workspace";

type AuthContextValue = {
  user: User | null;
  loading: boolean;
  logout: () => Promise<void>;
};

const AuthContext = createContext<AuthContextValue>({
  user: null,
  loading: true,
  logout: async () => {},
});

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    return onAuthStateChanged(auth, (u) => {
      setUser(u);
      setLoading(false);
    });
  }, []);

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      loading,
      logout: async () => {
        await signOut(auth);
      },
    }),
    [user, loading],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  return useContext(AuthContext);
}

// ---- Auth actions (ported from auth.js) -----------------------------------

export const passwordPolicyMessage =
  "Use at least 8 characters with uppercase, lowercase, a number, and a symbol.";

const NEXT_ALLOWLIST = new Set([
  "dashboard",
  "discover",
  "opportunities",
  "freelance",
  "track",
  "my-profile",
  "messages",
  "settings",
  "projects",
]);

export function postAuthDestination(search: string): string {
  const next = new URLSearchParams(search).get("next")?.replace(/^\/+/, "") || null;
  if (next && NEXT_ALLOWLIST.has(next)) return `/${next}`;
  if (next && /^campus-events\/[a-z0-9-]+$/.test(next)) {
    return `/${next}`;
  }
  return "/dashboard";
}

export async function resolvedPostAuthDestination(search: string): Promise<string> {
  const user = auth.currentUser;
  const requested = postAuthDestination(search);
  if (!user) return "/login";
  const snapshot = await getDoc(doc(db, "users", user.uid));
  const profile = snapshot.data() || {};
  const modes = accountModesFrom(profile.accountModes);
  if (!modes.includes("student")) {
    await setDoc(doc(db, "users", user.uid), {
      accountModes: ["student"],
      primaryWorkspace: "student",
      lastActiveWorkspace: "student",
      updatedAt: serverTimestamp(),
    }, { merge: true });
  }
  return requested;
}

export function strongPassword(password: string): boolean {
  return (
    password.length >= 8 &&
    /[A-Z]/.test(password) &&
    /[a-z]/.test(password) &&
    /[0-9]/.test(password) &&
    /[^A-Za-z0-9]/.test(password)
  );
}

export function validEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

export function cleanAuthError(error: unknown): string {
  const code = String((error as { code?: string })?.code || "");
  const map: Record<string, string> = {
    "auth/email-already-in-use":
      "This email already has a Nexora account. Please sign in instead.",
    "auth/invalid-credential": "The email or password is incorrect.",
    "auth/wrong-password": "The email or password is incorrect.",
    "auth/user-not-found": "The email or password is incorrect.",
    "auth/too-many-requests":
      "Too many attempts. Please wait a few minutes and try again.",
    "auth/network-request-failed":
      "Network error. Check your connection and try again.",
    "auth/popup-blocked":
      "The sign-in popup was blocked by the browser. Allow popups and try again.",
    "auth/popup-closed-by-user":
      "The Google sign-in window was closed before completion.",
    "auth/unauthorized-domain":
      "Google sign-in is not enabled for this domain yet. Use email login instead.",
    "auth/operation-not-allowed": "This sign-in method is not available right now.",
  };
  if (map[code]) return map[code];
  const raw = String((error as { message?: string })?.message || "");
  return (
    raw.replace(/^Firebase:\s*/i, "").replace(/\s*\(auth\/[^)]+\)\.?/i, "") ||
    "Authentication failed. Try again."
  );
}

async function writeUserProfile(user: User, overrides: Record<string, unknown> = {}) {
  await setDoc(
    doc(db, "users", user.uid),
    {
      displayName: user.displayName || "",
      email: user.email || "",
      emailVerified: Boolean(user.emailVerified),
      onboardingCompleted: false,
      updatedAt: serverTimestamp(),
      ...overrides,
    },
    { merge: true },
  );
}

const verificationSettings = {
  url: "https://tonexora.com/verify-email",
  handleCodeInApp: true,
};

export async function registerWithEmail(name: string, email: string, password: string) {
  const credential = await createUserWithEmailAndPassword(auth, email, password);
  await updateProfile(credential.user, { displayName: name });
  await writeUserProfile(credential.user, { displayName: name, email });
  await sendEmailVerification(credential.user, verificationSettings);
  await signOut(auth);
}

export async function loginWithEmail(email: string, password: string): Promise<boolean> {
  const credential = await signInWithEmailAndPassword(auth, email, password);
  await credential.user.reload();
  if (credential.user.emailVerified) {
    await credential.user.getIdToken(true);
    return true;
  }
  await sendEmailVerification(credential.user, verificationSettings);
  await signOut(auth);
  return false;
}

export async function loginWithProvider(providerName: "google" | "github"): Promise<boolean> {
  const provider =
    providerName === "github" ? new GithubAuthProvider() : new GoogleAuthProvider();
  if (providerName === "google") provider.setCustomParameters({ prompt: "select_account" });
  const credential = await signInWithPopup(auth, provider);
  await writeUserProfile(credential.user);
  await credential.user.reload();
  if (credential.user.emailVerified) return true;
  await signOut(auth);
  return false;
}

export async function resetPassword(email: string) {
  const origin =
    typeof window !== "undefined" && window.location.protocol.startsWith("http")
      ? `${window.location.origin}/login`
      : "https://tonexora.com/login";
  await sendPasswordResetEmail(auth, email, { url: origin, handleCodeInApp: false });
}
