import { Result, Spin } from "antd";
import { Navigate, Outlet, useLocation } from "react-router-dom";
import { useCurrentUserQuery } from "../../features/auth/api/use-current-user-query";
import { useAuthSession } from "../../features/auth/context/auth-session-context";
import type { StaffRole } from "../../features/auth/types/staff-user";

interface RoleGuardProps {
  allowedRoles: Array<Extract<StaffRole, "admin" | "lecturer">>;
}

export function RoleGuard({ allowedRoles }: RoleGuardProps) {
  const location = useLocation();
  const { firebaseUser, loading } = useAuthSession();
  const profile = useCurrentUserQuery();

  if (loading) return <Spin fullscreen tip="Đang tải phiên đăng nhập" />;
  if (!firebaseUser) return <Navigate replace to="/login" state={{ from: location }} />;
  if (profile.isLoading) return <Spin fullscreen tip="Đang tải hồ sơ nhân sự" />;
  if (profile.isError || !profile.data) {
    return <Result status="error" title="Không thể tải hồ sơ nhân sự" />;
  }
  if (profile.data.mustChangePassword) {
    return <Navigate replace to="/change-password" />;
  }
  if (profile.data.role === "student" || !allowedRoles.includes(profile.data.role)) {
    return <Navigate replace to="/forbidden" />;
  }
  return <Outlet />;
}
