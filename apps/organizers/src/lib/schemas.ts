import { z } from "zod";

/** Shared Nexora campus-event schemas.
 *
 *  These mirror the documents written by `campusEventApi` (nexora_app/functions/campus_events.js)
 *  and are the same shapes nexora_web and the Flutter app read. Keep them in sync with that
 *  function rather than reshaping them here — organiser data is shared, not owned by this app. */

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
  updatedAt: z.any().optional()
});
export type Organization = z.infer<typeof organizationSchema>;

export const organizationMemberSchema = z.object({
  uid: z.string(),
  email: z.string().default(""),
  displayName: z.string().default(""),
  role: z.enum(["owner", "admin", "event_manager", "check_in_staff", "viewer"]),
  createdAt: z.any().optional(),
  updatedAt: z.any().optional()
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
  updatedAt: z.any().optional()
});
export type OrganizationInvitation = z.infer<typeof organizationInvitationSchema>;

export const campusEventFieldSchema = z.object({
  id: z.string(),
  label: z.string(),
  type: z.enum(["text", "long_text", "single_choice", "multiple_choice", "consent"]),
  required: z.boolean().default(false),
  options: z.array(z.string()).default([]),
  order: z.number().default(0)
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
  updatedAt: z.any().optional()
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
  answers: z.record(z.string(), z.unknown()).default({}),
  registeredAt: z.any().optional(),
  checkedInAt: z.any().optional(),
  checkedInBy: z.string().optional(),
  cancellationReason: z.string().optional(),
  paymentStatus: z.enum(["not_required", "awaiting_reference", "pending_verification", "verified", "rejected"]).default("not_required"),
  paymentTransactionId: z.string().default(""),
  paymentSubmittedAt: z.any().optional(),
  paymentVerifiedAt: z.any().optional(),
  paymentVerifiedBy: z.string().optional(),
  paymentRejectionReason: z.string().optional()
});
export type CampusRegistration = z.infer<typeof campusRegistrationSchema>;

export const campusEventAuditLogSchema = z.object({
  id: z.string().optional(),
  actorId: z.string().default("system"),
  action: z.string(),
  details: z.record(z.string(), z.unknown()).default({}),
  createdAt: z.any().optional()
});
export type CampusEventAuditLog = z.infer<typeof campusEventAuditLogSchema>;

export const EVENT_STATUS_LABELS: Record<CampusEvent["status"], string> = {
  draft: "Draft",
  pending_review: "Pending review",
  published: "Published",
  registration_closed: "Registration closed",
  completed: "Completed",
  archived: "Archived",
  cancelled: "Cancelled"
};

export const REGISTRATION_STATUS_LABELS: Record<CampusRegistration["status"], string> = {
  forming: "Forming",
  confirmed: "Confirmed",
  waitlisted: "Waitlisted",
  cancelled: "Cancelled",
  checked_in: "Checked in",
  no_show: "No show"
};

export const PAYMENT_STATUS_LABELS: Record<CampusRegistration["paymentStatus"], string> = {
  not_required: "Not required",
  awaiting_reference: "Awaiting reference",
  pending_verification: "Pending verification",
  verified: "Verified",
  rejected: "Rejected"
};

export const ORGANIZATION_ROLE_LABELS: Record<OrganizationMember["role"], string> = {
  owner: "Owner",
  admin: "Admin",
  event_manager: "Event manager",
  check_in_staff: "Check-in staff",
  viewer: "Viewer"
};
