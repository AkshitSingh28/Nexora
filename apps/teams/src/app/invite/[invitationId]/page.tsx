import { Suspense } from "react";
import { InvitationAcceptance } from "@/components/invitation-acceptance";

export default async function InvitationPage({
  params
}: {
  params: Promise<{ invitationId: string }>;
}) {
  const { invitationId } = await params;
  return (
    <Suspense fallback={
      <main className="invitation-page">
        <span className="auth-spinner" />
        <strong>Opening your invitation…</strong>
      </main>
    }>
      <InvitationAcceptance invitationId={invitationId} />
    </Suspense>
  );
}
