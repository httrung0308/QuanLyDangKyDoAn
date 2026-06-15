import { Spin } from "antd";
import { Navigate, Outlet } from "react-router-dom";
import { useAuthSession } from "../../features/auth/context/auth-session-context";

export function AuthenticatedRoute() {
  const { firebaseUser, loading } = useAuthSession();
  if (loading) return <Spin fullscreen tip="Đang kiểm tra phiên đăng nhập" />;
  return firebaseUser ? <Outlet /> : <Navigate replace to="/login" />;
}
