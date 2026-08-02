import "@/styles/discover.css";
import { Suspense } from "react";
import { DiscoverFeed } from "@/components/dashboard/DiscoverFeed";

export default function DiscoverPage() {
  return (
    <div className="dashboard-scroll">
      <Suspense fallback={null}>
        <DiscoverFeed />
      </Suspense>
    </div>
  );
}
