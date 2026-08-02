import { DashboardGate } from "@/components/dashboard-gate";
import { TeamsProvider } from "@/components/teams-provider";
import { TeamsWorkspace } from "@/components/workspace";

export default function DashboardPage() {
  return (
    <DashboardGate>
      <TeamsProvider>
        <TeamsWorkspace />
      </TeamsProvider>
    </DashboardGate>
  );
}
