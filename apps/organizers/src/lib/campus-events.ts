"use client";

import type { User } from "firebase/auth";
import { collection, getDocs, limit, orderBy, query, where } from "firebase/firestore";
import { getDb } from "@/lib/firebase/client";
import {
  campusEventAuditLogSchema,
  campusEventFieldSchema,
  campusEventSchema,
  campusRegistrationSchema,
  organizationInvitationSchema,
  organizationMemberSchema,
  organizationSchema,
  type CampusEvent,
  type CampusEventAuditLog,
  type CampusEventField,
  type CampusRegistration,
  type Organization,
  type OrganizationInvitation,
  type OrganizationMember
} from "@/lib/schemas";

/** Shared campus-event backend. Writes go through this Cloud Function so that organiser
 *  data stays visible to the Flutter app and nexora_admin; reads come straight from
 *  Firestore. `organisers.tonexora.com` must be present in the function's ALLOWED_ORIGINS. */
const API_URL =
  process.env.NEXT_PUBLIC_CAMPUS_EVENT_API_URL ||
  "https://us-central1-link-app-99ebd.cloudfunctions.net/campusEventApi";

export { PUBLIC_SITE_URL, publicEventUrl } from "@/lib/site";

/** Producer-side actions only. The five participant actions (registerIndividual, createTeam,
 *  joinTeam, cancelRegistration, submitPaymentReference) belong to the student surfaces. */
export type CampusEventCommand =
  | "createOrganization"
  | "updateOrganization"
  | "inviteOrganizationMember"
  | "listOrganizationInvitations"
  | "listOrganizationPendingInvitations"
  | "acceptOrganizationInvitation"
  | "declineOrganizationInvitation"
  | "revokeOrganizationInvitation"
  | "updateOrganizationMemberRole"
  | "removeOrganizationMember"
  | "createEvent"
  | "updateEvent"
  | "submitEventForReview"
  | "setEventStatus"
  | "cloneEvent"
  | "setPaymentStatus"
  | "setRegistrationStatus"
  | "promoteWaitlist"
  | "exportRegistrations";

const ERROR_MESSAGES: Record<string, string> = {
  email_not_verified: "Verify your email before using organiser tools.",
  organization_name_required: "Add an organisation or club name.",
  event_title_required: "Add an event title.",
  event_incomplete: "Add the description, registration deadline and event start date before review.",
  invalid_event_dates: "Choose valid registration and event dates.",
  registration_open_after_close: "Registration must open before it closes.",
  registration_close_after_start: "Registration must close before the event starts.",
  event_end_before_start: "The event must end after it starts.",
  event_locked: "This event can no longer be edited.",
  event_not_draft: "Only a draft event can be submitted for review.",
  not_event_organizer: "You do not have access to this event.",
  not_organization_member: "You do not have access to this organisation.",
  organization_permission_denied: "Your organisation role does not allow this action.",
  member_email_required: "Enter the member's Nexora email address.",
  member_account_not_found: "No verified Nexora account was found for that email.",
  organization_member_limit: "This organisation has reached its 30-member limit.",
  organization_member_not_found: "That organisation member no longer exists.",
  organization_member_exists: "This person is already an organisation member.",
  invitation_not_found: "That invitation no longer exists.",
  invitation_not_available: "That invitation is no longer available.",
  invalid_organization_role: "Choose a valid organisation role.",
  owner_role_locked: "The organisation owner cannot be removed or reassigned.",
  invalid_status_transition: "That event status change is not available.",
  registration_not_confirmed: "Only confirmed attendees can be checked in or marked absent.",
  invalid_event_fee: "Enter a valid registration fee.",
  payment_payee_required: "Enter the school or organisation receiving the payment.",
  payment_upi_id_required: "Enter the school's UPI ID for a generated QR.",
  payment_authorization_required: "Confirm that you are authorised to use this payment account.",
  payment_not_pending_verification: "This payment is not awaiting verification.",
  payment_not_verified: "Verify payment before checking in this participant.",
  no_waitlist_place_available: "There is no open capacity with an eligible waitlisted registration.",
  registration_not_found: "That registration no longer exists.",
  request_failed: "The request could not be completed. Try again."
};

export class CampusEventError extends Error {
  code: string;
  constructor(code: string) {
    super(ERROR_MESSAGES[code] || code.replace(/_/g, " "));
    this.code = code;
  }
}

export async function campusEventCommand<T = Record<string, unknown>>(
  user: User,
  action: CampusEventCommand,
  payload: Record<string, unknown> = {}
): Promise<T> {
  const token = await user.getIdToken();
  let response: Response;
  try {
    response = await fetch(API_URL, {
      method: "POST",
      headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
      body: JSON.stringify({ action, ...payload })
    });
  } catch {
    throw new CampusEventError("request_failed");
  }
  const body = (await response.json().catch(() => ({}))) as { ok?: boolean; error?: string } & T;
  if (!response.ok || !body.ok) throw new CampusEventError(body.error || "request_failed");
  return body;
}

function millis(value: unknown): number {
  return value && typeof value === "object" && "toMillis" in value
    ? Number((value as { toMillis: () => number }).toMillis())
    : 0;
}

/** Firestore timestamps arrive as objects; normalise to epoch millis for rendering. */
export function toMillis(value: unknown): number {
  return millis(value);
}

export async function getOrganizationsForUser(uid: string): Promise<Organization[]> {
  const snapshot = await getDocs(query(collection(getDb(), "organizations"), where("memberIds", "array-contains", uid)));
  return snapshot.docs.flatMap((doc) => {
    const parsed = organizationSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getOrganizerEvents(organizationIds: string[]): Promise<CampusEvent[]> {
  if (organizationIds.length === 0) return [];
  const snapshots = await Promise.all(
    organizationIds.map((organizationId) =>
      getDocs(query(collection(getDb(), "campus_events"), where("organizationId", "==", organizationId)))
    )
  );
  const events = snapshots.flatMap((snapshot) =>
    snapshot.docs.flatMap((doc) => {
      const parsed = campusEventSchema.safeParse({ id: doc.id, ...doc.data() });
      return parsed.success ? [parsed.data] : [];
    })
  );
  return events.sort((a, b) => millis(b.updatedAt) - millis(a.updatedAt));
}

export async function getOrganizationMembers(organizationId: string): Promise<OrganizationMember[]> {
  const snapshot = await getDocs(collection(getDb(), "organizations", organizationId, "members"));
  return snapshot.docs
    .flatMap((doc) => {
      const parsed = organizationMemberSchema.safeParse({ uid: doc.id, ...doc.data() });
      return parsed.success ? [parsed.data] : [];
    })
    .sort((a, b) => (a.role === "owner" ? -1 : b.role === "owner" ? 1 : a.email.localeCompare(b.email)));
}

export async function getPendingInvitationsForOrganization(user: User, organizationId: string): Promise<OrganizationInvitation[]> {
  const result = await campusEventCommand<{ invitations: unknown[] }>(user, "listOrganizationPendingInvitations", { organizationId });
  return (result.invitations || []).flatMap((value) => {
    const parsed = organizationInvitationSchema.safeParse(value);
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getInvitationsForUser(user: User): Promise<OrganizationInvitation[]> {
  const result = await campusEventCommand<{ invitations: unknown[] }>(user, "listOrganizationInvitations");
  return (result.invitations || []).flatMap((value) => {
    const parsed = organizationInvitationSchema.safeParse(value);
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getEventFields(eventId: string): Promise<CampusEventField[]> {
  const snapshot = await getDocs(query(collection(getDb(), "campus_events", eventId, "form_fields"), orderBy("order", "asc")));
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusEventFieldSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getEventRegistrations(eventId: string): Promise<CampusRegistration[]> {
  const snapshot = await getDocs(query(collection(getDb(), "campus_events", eventId, "registrations"), orderBy("registeredAt", "desc")));
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusRegistrationSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getEventAuditLogs(eventId: string): Promise<CampusEventAuditLog[]> {
  const snapshot = await getDocs(
    query(collection(getDb(), "campus_events", eventId, "audit_logs"), orderBy("createdAt", "desc"), limit(200))
  );
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusEventAuditLogSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export function eventDate(value: string, includeTime = true): string {
  if (!value) return "To be announced";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value;
  return date.toLocaleString(
    "en-IN",
    includeTime
      ? { day: "numeric", month: "short", year: "numeric", hour: "numeric", minute: "2-digit" }
      : { day: "numeric", month: "short", year: "numeric" }
  );
}

export function eventModeLabel(mode: CampusEvent["mode"]): string {
  return mode === "in_person" ? "In person" : mode === "online" ? "Online" : "Hybrid";
}

/** Status transitions the backend will actually accept (validEventTransition in campus_events.js).
 *  draft and pending_review are driven by submitEventForReview / admin review, not setEventStatus. */
export function allowedStatusTransitions(status: CampusEvent["status"]): CampusEvent["status"][] {
  const transitions: Partial<Record<CampusEvent["status"], CampusEvent["status"][]>> = {
    published: ["registration_closed", "cancelled"],
    registration_closed: ["published", "completed", "cancelled"],
    completed: ["archived"],
    cancelled: ["archived"]
  };
  return transitions[status] || [];
}
