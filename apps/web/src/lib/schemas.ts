// Zod schemas for the Firestore collections the app reads. These replace the
// untyped object access in the legacy v2-dashboard.js with a validated boundary.
import { z } from "zod";

export const userProfileSchema = z.object({
  uid: z.string().optional(),
  displayName: z.string().default(""),
  email: z.string().default(""),
  emailVerified: z.boolean().default(false),
  onboardingCompleted: z.boolean().default(false),
  accountModes: z.array(z.enum(["student", "organizer"])).default([]),
  primaryWorkspace: z.enum(["student", "organizer"]).optional(),
  lastActiveWorkspace: z.enum(["student", "organizer"]).optional(),
  headline: z.string().optional(),
  bio: z.string().optional(),
  avatarUrl: z.string().optional(),
  skills: z.array(z.string()).optional(),
  role: z.string().optional(),
});
export type UserProfile = z.infer<typeof userProfileSchema>;

export const opportunitySchema = z.object({
  id: z.string().optional(),
  title: z.string().default("Untitled"),
  org: z.string().optional(),
  organization: z.string().optional(),
  type: z.string().optional(),
  category: z.string().optional(),
  location: z.string().optional(),
  tags: z.array(z.string()).optional(),
  deadline: z.string().optional(),
  url: z.string().optional(),
  description: z.string().optional(),
  logoUrl: z.string().optional(),
  createdAt: z.any().optional(),
});
export type Opportunity = z.infer<typeof opportunitySchema>;

export const trackerStatus = z.enum([
  "saved",
  "applied",
  "submitted",
  "interview",
  "offer",
  "rejected",
  "completed",
]);
export type TrackerStatus = z.infer<typeof trackerStatus>;

export const trackerItemSchema = z.object({
  id: z.string().optional(),
  title: z.string().default(""),
  org: z.string().optional(),
  status: trackerStatus.default("saved"),
  deadline: z.string().optional(),
  notes: z.string().optional(),
  updatedAt: z.any().optional(),
});
export type TrackerItem = z.infer<typeof trackerItemSchema>;

export const organizationSchema = z.object({
  id: z.string().optional(),
  name: z.string(),
  type: z.string().default("college_club"),
  description: z.string().default(""),
  website: z.string().default(""),
  contactEmail: z.string().default(""),
  ownerId: z.string(),
  memberIds: z.array(z.string()).default([]),
  status: z.enum(["pending", "verified", "rejected"]).default("pending"),
  reviewNote: z.string().default(""),
  createdAt: z.any().optional(),
  updatedAt: z.any().optional(),
});
export type Organization = z.infer<typeof organizationSchema>;

export const organizationMemberSchema = z.object({
  uid: z.string(),
  email: z.string().default(""),
  displayName: z.string().default(""),
  role: z.enum(["owner", "admin", "event_manager", "check_in_staff", "viewer"]),
  createdAt: z.any().optional(),
  updatedAt: z.any().optional(),
});
export type OrganizationMember = z.infer<typeof organizationMemberSchema>;

export const organizationInvitationSchema = z.object({
  id: z.string(),
  organizationId: z.string(),
  organizationName: z.string().default("Organization"),
  inviteeUid: z.string(),
  email: z.string().default(""),
  displayName: z.string().default(""),
  role: z.enum(["admin", "event_manager", "check_in_staff", "viewer"]),
  status: z.enum(["pending", "accepted", "declined", "revoked"]).default("pending"),
  createdAt: z.any().optional(),
  updatedAt: z.any().optional(),
});
export type OrganizationInvitation = z.infer<typeof organizationInvitationSchema>;

export const campusEventFieldSchema = z.object({
  id: z.string(),
  label: z.string(),
  type: z.enum(["text", "long_text", "single_choice", "multiple_choice", "consent"]),
  required: z.boolean().default(false),
  options: z.array(z.string()).default([]),
  order: z.number().default(0),
});
export type CampusEventField = z.infer<typeof campusEventFieldSchema>;

export const campusEventSchema = z.object({
  id: z.string().optional(),
  organizationId: z.string(),
  organizationName: z.string().default("Campus organizer"),
  organizerIds: z.array(z.string()).default([]),
  title: z.string(),
  slug: z.string(),
  summary: z.string().default(""),
  description: z.string().default(""),
  category: z.string().default("Competition"),
  mode: z.enum(["online", "in_person", "hybrid"]).default("in_person"),
  venue: z.string().default(""),
  eligibility: z.string().default(""),
  rules: z.string().default(""),
  contactEmail: z.string().default(""),
  website: z.string().default(""),
  registrationMode: z.enum(["individual", "team"]).default("individual"),
  registrationOpenAt: z.string().default(""),
  registrationCloseAt: z.string().default(""),
  eventStartAt: z.string().default(""),
  eventEndAt: z.string().default(""),
  capacity: z.number().default(100),
  teamMin: z.number().default(1),
  teamMax: z.number().default(1),
  paymentType: z.enum(["free", "upi_manual"]).default("free"),
  feeAmountPaise: z.number().int().default(0),
  paymentPayeeName: z.string().default(""),
  paymentQrMode: z.enum(["generated_upi", "uploaded_qr"]).default("generated_upi"),
  paymentUpiId: z.string().default(""),
  paymentQrUrl: z.string().default(""),
  paymentInstructions: z.string().default(""),
  paymentAuthorizationAccepted: z.boolean().default(false),
  status: z.enum(["draft", "pending_review", "published", "registration_closed", "completed", "archived", "cancelled"]).default("draft"),
  registrationCount: z.number().default(0),
  teamCount: z.number().default(0),
  reviewNote: z.string().default(""),
  clonedFromEventId: z.string().optional(),
  createdAt: z.any().optional(),
  updatedAt: z.any().optional(),
});
export type CampusEvent = z.infer<typeof campusEventSchema>;

export const campusRegistrationSchema = z.object({
  id: z.string().optional(),
  uid: z.string(),
  name: z.string(),
  email: z.string(),
  college: z.string().default(""),
  phone: z.string().default(""),
  registrationMode: z.enum(["individual", "team"]),
  teamId: z.string().optional(),
  role: z.string().optional(),
  status: z.enum(["forming", "confirmed", "waitlisted", "cancelled", "checked_in", "no_show"]),
  answers: z.record(z.unknown()).default({}),
  registeredAt: z.any().optional(),
  checkedInAt: z.any().optional(),
  checkedInBy: z.string().optional(),
  cancellationReason: z.string().optional(),
  paymentStatus: z.enum(["not_required", "awaiting_reference", "pending_verification", "verified", "rejected"]).default("not_required"),
  paymentTransactionId: z.string().default(""),
  paymentSubmittedAt: z.any().optional(),
  paymentVerifiedAt: z.any().optional(),
  paymentVerifiedBy: z.string().optional(),
  paymentRejectionReason: z.string().optional(),
});
export type CampusRegistration = z.infer<typeof campusRegistrationSchema>;

export const campusEventAuditLogSchema = z.object({
  id: z.string().optional(),
  actorId: z.string().default("system"),
  action: z.string(),
  details: z.record(z.unknown()).default({}),
  createdAt: z.any().optional(),
});
export type CampusEventAuditLog = z.infer<typeof campusEventAuditLogSchema>;

/** Safely coerce an unknown Firestore document into a typed value. */
export function parseOr<T>(schema: z.ZodType<T>, value: unknown, fallback: T): T {
  const result = schema.safeParse(value);
  return result.success ? result.data : fallback;
}
