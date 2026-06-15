import { Result, Spin } from "antd";
import { Navigate } from "react-router-dom";
import { useCurrentUserQuery } from "../../features/auth/api/use-current-user-query";
import { useAuthSession } from "../../features/auth/context/auth-session-context";

export function StaffEntryRedirect() {
  const { firebaseUser, loading } = useAuthSession();
  const profile = useCurrentUserQuery();
  if (loading) return <Spin fullscreen tip="Đang tải phiên đăng nhập" />;
  if (!firebaseUser) return <Navigate replace to="/login" />;
  if (profile.isLoading) return <Spin fullscreen tip="Đang tải hồ sơ nhân sự" />;
  if (!profile.data) return <Result status="error" title="Không thể điều hướng tài khoản" />;
  if (profile.data.mustChangePassword) return <Navigate replace to="/change-password" />;
  if (profile.data.role === "admin") return <Navigate replace to="/admin" />;
  if (profile.data.role === "lecturer") return <Navigate replace to="/lecturer" />;
  return <Navigate replace to="/forbidden" />;
}
