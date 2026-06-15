import type { StaffUser, StaffUserResponse } from "../types/staff-user";

export function normalizeStaffUser(user: StaffUserResponse): StaffUser {
  return {
    ...user,
    role: user.role.toLowerCase() as StaffUser["role"]
  };
}
