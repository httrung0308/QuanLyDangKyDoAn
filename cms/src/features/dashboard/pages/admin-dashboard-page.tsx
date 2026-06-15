import { AdminHomePage } from "../../admin/pages/admin-home-page";
import { StaffDashboardPage } from "./staff-dashboard-page";

export function AdminDashboardPage() {
  return (
    <>
      <StaffDashboardPage role="admin" />
      <AdminHomePage />
    </>
  );
}
