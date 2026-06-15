import { Result, Spin } from "antd";
import { lazy, Suspense } from "react";
import { Route, Routes } from "react-router-dom";
import { AuthenticatedRoute } from "./authenticated-route";
import { RoleGuard } from "./role-guard";
import { StaffEntryRedirect } from "./staff-entry-redirect";

const AuthShell = lazy(() => import("../layouts/auth-shell").then((module) => ({ default: module.AuthShell })));
const StaffShell = lazy(() => import("../layouts/staff-shell").then((module) => ({ default: module.StaffShell })));
const LoginPage = lazy(() => import("../../features/auth/pages/login-page").then((module) => ({ default: module.LoginPage })));
const ForcePasswordChangePage = lazy(() => import("../../features/auth/pages/force-password-change-page")
  .then((module) => ({ default: module.ForcePasswordChangePage })));
const AdminDashboardPage = lazy(() => import("../../features/dashboard/pages/admin-dashboard-page")
  .then((module) => ({ default: module.AdminDashboardPage })));
const CourseManagementPage = lazy(() => import("../../features/admin/pages/course-management-page")
  .then((module) => ({ default: module.CourseManagementPage })));
const LecturerManagementPage = lazy(() => import("../../features/admin/pages/lecturer-management-page")
  .then((module) => ({ default: module.LecturerManagementPage })));
const LecturerHomePage = lazy(() => import("../../features/lecturer/pages/lecturer-home-page")
  .then((module) => ({ default: module.LecturerHomePage })));
const LecturerDashboardPage = lazy(() => import("../../features/dashboard/pages/lecturer-dashboard-page")
  .then((module) => ({ default: module.LecturerDashboardPage })));
const CourseTopicWorkspacePage = lazy(() => import("../../features/lecturer/pages/course-topic-workspace-page")
  .then((module) => ({ default: module.CourseTopicWorkspacePage })));
const GroupOversightPage = lazy(() => import("../../features/groups/pages/group-oversight-page")
  .then((module) => ({ default: module.GroupOversightPage })));

export function AppRouter() {
  return (
    <Suspense fallback={<Spin fullscreen tip="Đang tải không gian làm việc" />}>
      <Routes>
        <Route path="/" element={<StaffEntryRedirect />} />
        <Route element={<AuthShell />}>
          <Route path="/login" element={<LoginPage />} />
        </Route>
        <Route element={<AuthenticatedRoute />}>
          <Route path="/change-password" element={<ForcePasswordChangePage />} />
        </Route>
        <Route element={<RoleGuard allowedRoles={["admin"]} />}>
          <Route element={<StaffShell role="admin" />}>
            <Route path="/admin" element={<AdminDashboardPage />} />
            <Route path="/admin/courses" element={<CourseManagementPage />} />
            <Route path="/admin/courses/:courseId/topics" element={<CourseTopicWorkspacePage role="admin" />} />
            <Route path="/admin/courses/:courseId/groups" element={<GroupOversightPage role="admin" />} />
            <Route path="/admin/lecturers" element={<LecturerManagementPage />} />
          </Route>
        </Route>
        <Route element={<RoleGuard allowedRoles={["lecturer"]} />}>
          <Route element={<StaffShell role="lecturer" />}>
            <Route path="/lecturer" element={<LecturerDashboardPage />} />
            <Route path="/lecturer/courses" element={<LecturerHomePage />} />
            <Route path="/lecturer/courses/:courseId/topics" element={<CourseTopicWorkspacePage role="lecturer" />} />
            <Route path="/lecturer/courses/:courseId/groups" element={<GroupOversightPage role="lecturer" />} />
          </Route>
        </Route>
        <Route path="/forbidden" element={<Result status="403" title="Cần quyền truy cập nhân sự" />} />
        <Route path="*" element={<Result status="404" title="Không tìm thấy trang" />} />
      </Routes>
    </Suspense>
  );
}
