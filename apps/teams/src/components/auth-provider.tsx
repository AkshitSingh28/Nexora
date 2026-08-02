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
import {
  createUserWithEmailAndPassword,
  GoogleAuthProvider,
  onAuthStateChanged,
  sendPasswordResetEmail,
  signInWithEmailAndPassword,
  signInWithPopup,
  signOut,
  updateProfile
} from "firebase/auth";
import { getFirebaseServices, isFirebaseConfigured } from "@/lib/firebase/client";

const AUTH_STORAGE_KEY = "nexora-teams-auth-v1";

export interface AuthUser {
  uid: string;
  displayName: string;
  email: string;
  photoURL?: string;
  demo: boolean;
}

interface AuthContextValue {
  user: AuthUser | null;
  loading: boolean;
  demoMode: boolean;
  configurationError: string | null;
  signIn: (email: string, password: string) => Promise<void>;
  signUp: (name: string, email: string, password: string) => Promise<void>;
  signInWithGoogle: () => Promise<void>;
  resetPassword: (email: string) => Promise<void>;
  signOutUser: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

function useDemoAuth() {
  return process.env.NEXT_PUBLIC_TEAMS_DEMO_MODE === "true";
}

function demoUser(name: string, email: string): AuthUser {
  return {
    uid: `demo-${email.toLowerCase().replace(/[^a-z0-9]/g, "-")}`,
    displayName: name || email.split("@")[0],
    email,
    demo: true
  };
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null);
  const [loading, setLoading] = useState(true);
  const demo = useDemoAuth();
  const configured = isFirebaseConfigured();
  const configurationError = !demo && !configured
    ? "Nexora Teams authentication is not configured for this deployment."
    : null;

  useEffect(() => {
    if (demo) {
      const stored = window.localStorage.getItem(AUTH_STORAGE_KEY);
      if (stored) {
        try {
          // eslint-disable-next-line react-hooks/set-state-in-effect
          setUser(JSON.parse(stored) as AuthUser);
        } catch {
          window.localStorage.removeItem(AUTH_STORAGE_KEY);
        }
      }
      setLoading(false);
      return;
    }

    if (!configured) {
      setLoading(false);
      return;
    }

    const { auth } = getFirebaseServices();
    return onAuthStateChanged(auth, (firebaseUser) => {
      setUser(firebaseUser ? {
        uid: firebaseUser.uid,
        displayName: firebaseUser.displayName || firebaseUser.email?.split("@")[0] || "Member",
        email: firebaseUser.email || "",
        photoURL: firebaseUser.photoURL || undefined,
        demo: false
      } : null);
      setLoading(false);
    });
  }, [configured, demo]);

  const storeDemoUser = useCallback((nextUser: AuthUser) => {
    window.localStorage.setItem(AUTH_STORAGE_KEY, JSON.stringify(nextUser));
    setUser(nextUser);
  }, []);

  const signInUser = useCallback(async (email: string, password: string) => {
    if (demo) {
      if (!email.includes("@") || password.length < 6) {
        throw new Error("Enter a valid email and a password with at least 6 characters.");
      }
      storeDemoUser(demoUser(email.split("@")[0], email));
      return;
    }
    if (!configured) throw new Error(configurationError ?? "Firebase authentication is unavailable.");
    await signInWithEmailAndPassword(getFirebaseServices().auth, email, password);
  }, [configurationError, configured, demo, storeDemoUser]);

  const signUpUser = useCallback(async (name: string, email: string, password: string) => {
    if (demo) {
      if (name.trim().length < 2 || !email.includes("@") || password.length < 6) {
        throw new Error("Add your name, a valid email and a password with at least 6 characters.");
      }
      storeDemoUser(demoUser(name.trim(), email));
      return;
    }
    if (!configured) throw new Error(configurationError ?? "Firebase authentication is unavailable.");
    const credential = await createUserWithEmailAndPassword(getFirebaseServices().auth, email, password);
    await updateProfile(credential.user, { displayName: name.trim() });
    setUser({
      uid: credential.user.uid,
      displayName: name.trim(),
      email: credential.user.email ?? email,
      photoURL: credential.user.photoURL ?? undefined,
      demo: false
    });
  }, [configurationError, configured, demo, storeDemoUser]);

  const googleSignIn = useCallback(async () => {
    if (demo) {
      storeDemoUser(demoUser("Akshit", "akshit@example.com"));
      return;
    }
    if (!configured) throw new Error(configurationError ?? "Firebase authentication is unavailable.");
    const provider = new GoogleAuthProvider();
    provider.setCustomParameters({ prompt: "select_account" });
    await signInWithPopup(getFirebaseServices().auth, provider);
  }, [configurationError, configured, demo, storeDemoUser]);

  const resetPassword = useCallback(async (email: string) => {
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.includes("@")) {
      throw new Error("Enter your email address first.");
    }
    if (demo) {
      throw new Error("Password reset is available on the production Nexora Teams portal.");
    }
    if (!configured) throw new Error(configurationError ?? "Firebase authentication is unavailable.");
    try {
      await sendPasswordResetEmail(getFirebaseServices().auth, normalizedEmail);
    } catch (caught) {
      // Preserve account-enumeration resistance even if the Auth project has
      // not enabled Firebase's email-enumeration protection yet.
      if ((caught as { code?: string }).code === "auth/user-not-found") return;
      throw caught;
    }
  }, [configurationError, configured, demo]);

  const signOutUser = useCallback(async () => {
    if (demo) {
      window.localStorage.removeItem(AUTH_STORAGE_KEY);
      setUser(null);
      return;
    }
    if (!configured) {
      setUser(null);
      return;
    }
    await signOut(getFirebaseServices().auth);
  }, [configured, demo]);

  const value = useMemo(() => ({
    user,
    loading,
    demoMode: demo,
    configurationError,
    signIn: signInUser,
    signUp: signUpUser,
    signInWithGoogle: googleSignIn,
    resetPassword,
    signOutUser
  }), [
    configurationError,
    demo,
    googleSignIn,
    loading,
    resetPassword,
    signInUser,
    signOutUser,
    signUpUser,
    user
  ]);

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error("useAuth must be used inside AuthProvider");
  return context;
}
