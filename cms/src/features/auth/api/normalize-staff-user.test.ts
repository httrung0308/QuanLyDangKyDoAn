import { describe, expect, it } from "vitest";
import { normalizeStaffUser } from "./normalize-staff-user";

describe("normalizeStaffUser", () => {
  it("normalizes backend enum role casing for CMS routing", () => {
    expect(normalizeStaffUser({
      id: "u1",
      email: "admin@test.com",
      role: "ADMIN",
      mustChangePassword: false,
      isActive: true
    }).role).toBe("admin");
  });
});
