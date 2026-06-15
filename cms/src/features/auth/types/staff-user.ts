export type StaffRole = "admin" | "lecturer" | "student";

export interface StaffUser {
  id: string;
  email: string;
  displayName?: string;
  role: StaffRole;
  mustChangePassword: boolean;
  isActive: boolean;
}

export interface StaffUserResponse extends Omit<StaffUser, "role"> {
  role: StaffRole | Uppercase<StaffRole>;
}
