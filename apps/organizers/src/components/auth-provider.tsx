"use client";

import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import { createUserWithEmailAndPassword, GoogleAuthProvider, onAuthStateChanged, sendPasswordResetEmail, signInWithEmailAndPassword, signInWithPopup, signOut, updateProfile, type User } from "firebase/auth";
import { getFirebaseServices, isFirebaseConfigured } from "@/lib/firebase/client";

interface AuthContextValue {
  user: User | null;
  loading: boolean;
  configurationError: string | null;
  signIn: (email: string, password: string) => Promise<void>;
  signUp: (name: string, email: string, password: string) => Promise<void>;
  signInWithGoogle: () => Promise<void>;
  resetPassword: (email: string) => Promise<void>;
  signOutUser: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const configured = isFirebaseConfigured();
  const [loading, setLoading] = useState(configured);
  const configurationError = configured ? null : "Nexora Organisers authentication is not configured.";

  useEffect(() => {
    if (!configured) return;
    return onAuthStateChanged(getFirebaseServices().auth, next => { setUser(next); setLoading(false); });
  }, [configured]);

  const signIn = useCallback(async (email: string, password: string) => {
    if (!configured) throw new Error(configurationError ?? "Authentication unavailable.");
    await signInWithEmailAndPassword(getFirebaseServices().auth, email.trim(), password);
  }, [configurationError, configured]);

  const signUp = useCallback(async (name: string, email: string, password: string) => {
    if (!configured) throw new Error(configurationError ?? "Authentication unavailable.");
    const credential = await createUserWithEmailAndPassword(getFirebaseServices().auth, email.trim(), password);
    await updateProfile(credential.user, { displayName: name.trim() });
    await credential.user.reload();
    setUser(getFirebaseServices().auth.currentUser);
  }, [configurationError, configured]);

  const signInWithGoogle = useCallback(async () => {
    if (!configured) throw new Error(configurationError ?? "Authentication unavailable.");
    const provider = new GoogleAuthProvider(); provider.setCustomParameters({ prompt: "select_account" });
    await signInWithPopup(getFirebaseServices().auth, provider);
  }, [configurationError, configured]);

  const resetPassword = useCallback(async (email: string) => {
    if (!email.includes("@")) throw new Error("Enter your email address first.");
    if (!configured) throw new Error(configurationError ?? "Authentication unavailable.");
    await sendPasswordResetEmail(getFirebaseServices().auth, email.trim());
  }, [configurationError, configured]);

  const signOutUser = useCallback(async () => {
    if (configured) await signOut(getFirebaseServices().auth);
  }, [configured]);

  const value = useMemo(() => ({ user, loading, configurationError, signIn, signUp, signInWithGoogle, resetPassword, signOutUser }), [user, loading, configurationError, signIn, signUp, signInWithGoogle, resetPassword, signOutUser]);
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error("useAuth must be used inside AuthProvider");
  return context;
}
