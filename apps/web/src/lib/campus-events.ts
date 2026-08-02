"use client";

import type { User } from "firebase/auth";
import {
  collection,
  getDocs,
  limit,
  orderBy,
  query,
  where,
} from "firebase/firestore";
import { db } from "@/lib/firebase/client";
import {
  campusEventFieldSchema,
  campusEventAuditLogSchema,
  campusEventSchema,
  campusRegistrationSchema,
  organizationMemberSchema,
  organizationInvitationSchema,
  organizationSchema,
  type CampusEvent,
  type CampusEventAuditLog,
  type CampusEventField,
  type CampusRegistration,
  type Organization,
  type OrganizationMember,
  type OrganizationInvitation,
} from "@/lib/schemas";

const API_URL =
  process.env.NEXT_PUBLIC_CAMPUS_EVENT_API_URL ||
  "https://us-central1-link-app-99ebd.cloudfunctions.net/campusEventApi";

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
  | "registerIndividual"
  | "createTeam"
  | "joinTeam"
  | "cancelRegistration"
  | "submitPaymentReference"
  | "setPaymentStatus"
  | "setRegistrationStatus"
  | "promoteWaitlist"
  | "exportRegistrations";

const ERROR_MESSAGES: Record<string, string> = {
  email_not_verified: "Verify your email before using organizer tools.",
  organization_name_required: "Add an organization or club name.",
  event_title_required: "Add an event title.",
  event_incomplete: "Add the description, registration deadline, and event start date before review.",
  invalid_event_dates: "Choose valid registration and event dates.",
  registration_open_after_close: "Registration must open before it closes.",
  registration_close_after_start: "Registration must close before the event starts.",
  event_end_before_start: "The event must end after it starts.",
  event_locked: "This event can no longer be edited.",
  already_registered: "You are already registered for this event.",
  registration_not_open: "Registration is not open for this event.",
  registration_not_started: "Registration has not started yet.",
  registration_closed: "Registration for this event has closed.",
  invalid_invite_code: "That team invitation code is not valid.",
  team_full: "This team has reached its maximum size.",
  not_event_organizer: "You do not have access to this event.",
  not_organization_member: "You do not have access to this organization.",
  organization_permission_denied: "Your organization role does not allow this action.",
  member_email_required: "Enter the member’s Nexora email address.",
  member_account_not_found: "No verified Nexora account was found for that email.",
  organization_member_limit: "This organization has reached its 30-member limit.",
  organization_member_not_found: "That organization member no longer exists.",
  organization_member_exists: "This person is already an organization member.",
  invitation_not_found: "That invitation no longer exists.",
  invitation_not_available: "That invitation is no longer available.",
  invalid_organization_role: "Choose a valid organization role.",
  owner_role_locked: "The organization owner cannot be removed or reassigned.",
  invalid_status_transition: "That event status change is not available.",
  registration_not_confirmed: "Only confirmed attendees can be checked in or marked absent.",
  invalid_event_fee: "Enter a valid registration fee.",
  payment_payee_required: "Enter the school or organization receiving the payment.",
  payment_upi_id_required: "Enter the school’s UPI ID for a generated QR.",
  payment_qr_image_required: "Upload the school’s UPI QR image.",
  invalid_payment_qr_image: "Upload a valid PNG QR image smaller than 250 KB.",
  payment_authorization_required: "Confirm that you are authorized to use this payment account.",
  invalid_payment_reference: "Enter a valid UPI transaction ID.",
  duplicate_payment_reference: "That transaction ID has already been submitted.",
  waitlisted_payment_not_required: "Do not pay while you are waitlisted.",
  payment_reference_locked: "This payment reference can no longer be changed.",
  payment_not_pending_verification: "This payment is not awaiting verification.",
  payment_not_verified: "Verify payment before checking in this participant.",
  no_waitlist_place_available: "There is no open capacity with an eligible waitlisted registration.",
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
  payload: Record<string, unknown> = {},
): Promise<T> {
  const token = await user.getIdToken();
  const response = await fetch(API_URL, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ action, ...payload }),
  });
  const body = (await response.json().catch(() => ({}))) as { ok?: boolean; error?: string } & T;
  if (!response.ok || !body.ok) throw new CampusEventError(body.error || "request_failed");
  return body;
}

export async function getOrganizationsForUser(uid: string): Promise<Organization[]> {
  const snapshot = await getDocs(query(collection(db, "organizations"), where("memberIds", "array-contains", uid)));
  return snapshot.docs.flatMap((doc) => {
    const parsed = organizationSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getOrganizerEvents(organizationIds: string[]): Promise<CampusEvent[]> {
  const snapshots = await Promise.all(organizationIds.map((organizationId) =>
    getDocs(query(collection(db, "campus_events"), where("organizationId", "==", organizationId))),
  ));
  const events = snapshots.flatMap((snapshot) => snapshot.docs.flatMap((doc) => {
    const parsed = campusEventSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  }));
  const millis = (value: unknown) => value && typeof value === "object" && "toMillis" in value
    ? Number((value as { toMillis: () => number }).toMillis())
    : 0;
  return events.sort((a, b) => millis(b.updatedAt) - millis(a.updatedAt));
}

export async function getOrganizationMembers(organizationId: string): Promise<OrganizationMember[]> {
  const snapshot = await getDocs(collection(db, "organizations", organizationId, "members"));
  return snapshot.docs.flatMap((doc) => {
    const parsed = organizationMemberSchema.safeParse({ uid: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  }).sort((a, b) => a.role === "owner" ? -1 : b.role === "owner" ? 1 : a.email.localeCompare(b.email));
}

export async function getInvitationsForUser(user: User): Promise<OrganizationInvitation[]> {
  const result = await campusEventCommand<{ invitations: unknown[] }>(user, "listOrganizationInvitations");
  return result.invitations.flatMap((value) => {
    const parsed = organizationInvitationSchema.safeParse(value);
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getPendingInvitationsForOrganization(user: User, organizationId: string): Promise<OrganizationInvitation[]> {
  const result = await campusEventCommand<{ invitations: unknown[] }>(user, "listOrganizationPendingInvitations", { organizationId });
  return result.invitations.flatMap((value) => {
    const parsed = organizationInvitationSchema.safeParse(value);
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getPublishedEvents(): Promise<CampusEvent[]> {
  const snapshot = await getDocs(
    query(collection(db, "campus_events"), where("status", "==", "published"), orderBy("eventStartAt", "asc")),
  );
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusEventSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getPublishedEventBySlug(slug: string): Promise<CampusEvent | null> {
  const snapshot = await getDocs(
    query(collection(db, "campus_events"), where("status", "in", ["published", "registration_closed", "completed", "cancelled"]), where("slug", "==", slug)),
  );
  const doc = snapshot.docs[0];
  if (!doc) return null;
  const parsed = campusEventSchema.safeParse({ id: doc.id, ...doc.data() });
  return parsed.success ? parsed.data : null;
}

export async function getEventFields(eventId: string): Promise<CampusEventField[]> {
  const snapshot = await getDocs(query(collection(db, "campus_events", eventId, "form_fields"), orderBy("order", "asc")));
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusEventFieldSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getEventRegistrations(eventId: string): Promise<CampusRegistration[]> {
  const snapshot = await getDocs(query(collection(db, "campus_events", eventId, "registrations"), orderBy("registeredAt", "desc")));
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusRegistrationSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export async function getEventAuditLogs(eventId: string): Promise<CampusEventAuditLog[]> {
  const snapshot = await getDocs(query(collection(db, "campus_events", eventId, "audit_logs"), orderBy("createdAt", "desc"), limit(200)));
  return snapshot.docs.flatMap((doc) => {
    const parsed = campusEventAuditLogSchema.safeParse({ id: doc.id, ...doc.data() });
    return parsed.success ? [parsed.data] : [];
  });
}

export function eventDate(value: string, includeTime = true): string {
  if (!value) return "To be announced";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value;
  return date.toLocaleString("en-IN", includeTime
    ? { day: "numeric", month: "short", year: "numeric", hour: "numeric", minute: "2-digit" }
    : { day: "numeric", month: "short", year: "numeric" });
}

export function eventModeLabel(mode: CampusEvent["mode"]): string {
  return mode === "in_person" ? "In person" : mode === "online" ? "Online" : "Hybrid";
}
