import { describe, expect, it } from "vitest";
import { currentUserQueryKey } from "./current-user-query-key";

describe("currentUserQueryKey", () => {
  it("scopes the cached server profile by Firebase uid", () => {
    expect(currentUserQueryKey("admin-uid")).not.toEqual(currentUserQueryKey("lecturer-uid"));
    expect(currentUserQueryKey("admin-uid")).toEqual(["current-user", "admin-uid"]);
  });
});
