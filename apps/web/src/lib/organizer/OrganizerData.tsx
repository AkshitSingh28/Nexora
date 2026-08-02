"use client";

import { createContext, useCallback, useContext, useEffect, useState, type ReactNode } from "react";
import { useAuth } from "@/lib/auth-context";
import { getOrganizerEvents, getOrganizationsForUser } from "@/lib/campus-events";
import type { CampusEvent, Organization } from "@/lib/schemas";

type OrganizerDataValue = {
  organizations: Organization[];
  selectedOrganization?: Organization;
  selectedOrganizationId: string;
  setSelectedOrganizationId: (organizationId: string) => void;
  allEvents: CampusEvent[];
  events: CampusEvent[];
  loading: boolean;
  error: string;
  refresh: () => Promise<void>;
};

const OrganizerDataContext = createContext<OrganizerDataValue>({
  organizations: [], selectedOrganizationId: "", setSelectedOrganizationId: () => {}, allEvents: [], events: [], loading: true, error: "", refresh: async () => {},
});

export function OrganizerDataProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [organizations, setOrganizations] = useState<Organization[]>([]);
  const [allEvents, setAllEvents] = useState<CampusEvent[]>([]);
  const [selectedOrganizationId, setSelectedOrganizationIdState] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const refresh = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    setError("");
    try {
      const nextOrganizations = await getOrganizationsForUser(user.uid);
      const nextEvents = await getOrganizerEvents(nextOrganizations.flatMap((organization) => organization.id ? [organization.id] : []));
      setOrganizations(nextOrganizations);
      setAllEvents(nextEvents);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not load organizer workspace.");
    } finally {
      setLoading(false);
    }
  }, [user]);

  useEffect(() => { void refresh(); }, [refresh]);

  useEffect(() => {
    if (!user || organizations.length === 0) return;
    const key = `nexora-organizer-organization:${user.uid}`;
    const stored = window.localStorage.getItem(key) || "";
    const next = organizations.some((organization) => organization.id === selectedOrganizationId)
      ? selectedOrganizationId
      : organizations.some((organization) => organization.id === stored) ? stored : organizations[0]?.id || "";
    if (next !== selectedOrganizationId) setSelectedOrganizationIdState(next);
  }, [organizations, selectedOrganizationId, user]);

  const setSelectedOrganizationId = useCallback((organizationId: string) => {
    setSelectedOrganizationIdState(organizationId);
    if (user) window.localStorage.setItem(`nexora-organizer-organization:${user.uid}`, organizationId);
  }, [user]);

  const selectedOrganization = organizations.find((organization) => organization.id === selectedOrganizationId);
  const events = selectedOrganizationId
    ? allEvents.filter((event) => event.organizationId === selectedOrganizationId)
    : allEvents;

  return (
    <OrganizerDataContext.Provider value={{ organizations, selectedOrganization, selectedOrganizationId, setSelectedOrganizationId, allEvents, events, loading, error, refresh }}>
      {children}
    </OrganizerDataContext.Provider>
  );
}

export function useOrganizerData() {
  return useContext(OrganizerDataContext);
}
