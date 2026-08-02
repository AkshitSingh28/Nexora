import { describe, expect, it } from "vitest";
import { TEAMS_COLLECTIONS, TEAMS_STORAGE_ROOT } from "@/lib/firebase/collections";

describe("Firebase isolation boundary", () => {
  it("namespaces every Firestore collection", () => {
    for (const collection of Object.values(TEAMS_COLLECTIONS)) {
      expect(collection.startsWith("teams_")).toBe(true);
      expect(collection.endsWith("_v1")).toBe(true);
    }
  });

  it("uses a dedicated Storage root", () => {
    expect(TEAMS_STORAGE_ROOT).toBe("teams-v1");
  });
});
