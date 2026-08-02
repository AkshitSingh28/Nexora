"use client";

// Loads the freelance_jobs collection (ported from loadFreelanceJobs in
// v2-dashboard.js) via TanStack Query.
import { useQuery } from "@tanstack/react-query";
import { collection, getDocs } from "firebase/firestore";
import { db } from "@/lib/firebase/client";

export type FreelanceJob = {
  id: string;
  title?: string;
  clientName?: string;
  clientLogo?: string;
  category?: string;
  duration?: string;
  posted?: string;
  budget?: number;
  skills?: string[];
  brief?: string;
  [key: string]: unknown;
};

export function useFreelanceJobs() {
  return useQuery({
    queryKey: ["freelance_jobs"],
    queryFn: async (): Promise<FreelanceJob[]> => {
      try {
        const snap = await getDocs(collection(db, "freelance_jobs"));
        return snap.docs.map((d) => ({ id: d.id, ...(d.data() as object) }) as FreelanceJob);
      } catch {
        return [];
      }
    },
  });
}
