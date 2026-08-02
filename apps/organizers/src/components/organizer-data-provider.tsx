"use client";

import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import { useAuth } from "@/components/auth-provider";
import {
  campusEventCommand,
  CampusEventError,
  getOrganizationMembers,
  getOrganizationsForUser,
  getOrganizerEvents,
  getPendingInvitationsForOrganization,
  type CampusEventCommand
} from "@/lib/campus-events";
import type { CampusEvent, Organization, OrganizationInvitation, OrganizationMember } from "@/lib/schemas";

interface OrganizerDataValue {
  organizations: Organization[];
  selectedOrganization?: Organization;
  selectedOrganizationId: string;
  setSelectedOrganizationId: (organizationId: string) => void;
  events: CampusEvent[];
  members: OrganizationMember[];
  invitations: OrganizationInvitation[];
  loading: boolean;
  busy: boolean;
  error: string;
  clearError: () => void;
  refresh: () => Promise<void>;
  /** Run a producer command against campusEventApi, then refresh. Surfaces errors in context. */
  run: <T = Record<string, unknown>>(action: CampusEventCommand, payload?: Record<string, unknown>, options?: { refresh?: boolean }) => Promise<T | null>;
}

const OrganizerDataContext = createContext<OrganizerDataValue | null>(null);

const STORAGE_KEY = "nexora-organisers-organization";

export function OrganizerDataProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [organizations, setOrganizations] = useState<Organization[]>([]);
  const [allEvents, setAllEvents] = useState<CampusEvent[]>([]);
  const [members, setMembers] = useState<OrganizationMember[]>([]);
  const [invitations, setInvitations] = useState<OrganizationInvitation[]>([]);
  const [preferredOrganizationId, setPreferredOrganizationId] = useState("");
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  const refresh = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    try {
      const nextOrganizations = await getOrganizationsForUser(user.uid);
      const nextEvents = await getOrganizerEvents(nextOrganizations.flatMap((organization) => (organization.id ? [organization.id] : [])));
      setOrganizations(nextOrganizations);
      setAllEvents(nextEvents);
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : "Could not load your organiser workspace.");
    } finally {
      setLoading(false);
    }
  }, [user]);

  useEffect(() => {
    let cancelled = false;
    // Deferred so the first state update lands outside the effect body.
    void Promise.resolve().then(() => { if (!cancelled) void refresh(); });
    return () => { cancelled = true; };
  }, [refresh]);

  /** Derived, not synced: the stored preference wins when it still exists, otherwise the
   *  first organisation. This keeps the selection valid as the list loads without an effect. */
  const selectedOrganizationId = useMemo(() => {
    if (organizations.some((organization) => organization.id === preferredOrganizationId)) return preferredOrganizationId;
    const stored = typeof window !== "undefined" && user ? window.localStorage.getItem(`${STORAGE_KEY}:${user.uid}`) || "" : "";
    if (organizations.some((organization) => organization.id === stored)) return stored;
    return organizations[0]?.id || "";
  }, [organizations, preferredOrganizationId, user]);

  // Members and pending invitations belong to the selected organisation.
  useEffect(() => {
    let cancelled = false;
    const load = async () => {
      if (!user || !selectedOrganizationId) return { members: [] as OrganizationMember[], invitations: [] as OrganizationInvitation[] };
      const [nextMembers, nextInvitations] = await Promise.all([
        getOrganizationMembers(selectedOrganizationId),
        getPendingInvitationsForOrganization(user, selectedOrganizationId).catch(() => [] as OrganizationInvitation[])
      ]);
      return { members: nextMembers, invitations: nextInvitations };
    };
    void load()
      .then((result) => { if (!cancelled) { setMembers(result.members); setInvitations(result.invitations); } })
      .catch(() => { if (!cancelled) { setMembers([]); setInvitations([]); } });
    return () => { cancelled = true; };
  }, [selectedOrganizationId, user, allEvents]);

  const setSelectedOrganizationId = useCallback(
    (organizationId: string) => {
      setPreferredOrganizationId(organizationId);
      if (user) window.localStorage.setItem(`${STORAGE_KEY}:${user.uid}`, organizationId);
    },
    [user]
  );

  const run = useCallback(
    async <T,>(action: CampusEventCommand, payload: Record<string, unknown> = {}, options: { refresh?: boolean } = {}) => {
      if (!user) return null;
      setBusy(true);
      setError("");
      try {
        const result = await campusEventCommand<T>(user, action, payload);
        if (options.refresh !== false) await refresh();
        return result;
      } catch (reason) {
        setError(reason instanceof CampusEventError ? reason.message : reason instanceof Error ? reason.message : "That action could not be completed.");
        return null;
      } finally {
        setBusy(false);
      }
    },
    [refresh, user]
  );

  const selectedOrganization = organizations.find((organization) => organization.id === selectedOrganizationId);
  const events = useMemo(
    () => (selectedOrganizationId ? allEvents.filter((event) => event.organizationId === selectedOrganizationId) : allEvents),
    [allEvents, selectedOrganizationId]
  );

  const value = useMemo<OrganizerDataValue>(
    () => ({
      organizations,
      selectedOrganization,
      selectedOrganizationId,
      setSelectedOrganizationId,
      events,
      members,
      invitations,
      loading,
      busy,
      error,
      clearError: () => setError(""),
      refresh,
      run
    }),
    [busy, error, events, invitations, loading, members, organizations, refresh, run, selectedOrganization, selectedOrganizationId, setSelectedOrganizationId]
  );

  return <OrganizerDataContext.Provider value={value}>{children}</OrganizerDataContext.Provider>;
}

export function useOrganizerData() {
  const context = useContext(OrganizerDataContext);
  if (!context) throw new Error("useOrganizerData must be used inside OrganizerDataProvider");
  return context;
}
