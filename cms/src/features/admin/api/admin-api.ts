import { apiClient, type ApiEnvelope } from "../../../lib/http/api-client";

export interface PageResponse<T> {
  items: T[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
  hasNext: boolean;
  hasPrevious: boolean;
}

export interface DashboardStats {
  students: number;
  lecturers: number;
  activeCourses: number;
  totalTopics: number;
  pendingRegistrations: number;
  totalGroups: number;
  registeredGroups: number;
}

export interface AdminUser {
  id: string;
  email: string;
  displayName?: string;
  role: "ADMIN" | "LECTURER" | "STUDENT" | "admin" | "lecturer" | "student";
  mssv?: string;
  faculty?: string;
  avatarUrl?: string;
  isActive: boolean;
}

export interface CourseSummary {
  id: string;
  name: string;
  code: string;
  semester: string;
  academicYear: string;
  faculty: string;
  status: string;
  allowCustomTopic: boolean;
  lecturerCount: number;
}

export interface CourseDetail extends Omit<CourseSummary, "lecturerCount"> {
  minGroupSize: number;
  maxGroupSize: number;
  lecturerIds: string[];
}

export interface CoursePayload {
  name: string;
  code: string;
  semester: string;
  academicYear: string;
  faculty: string;
  minGroupSize?: number;
  maxGroupSize?: number;
  allowCustomTopic: boolean;
  lecturerIds?: string[];
  enrolledClasses?: string[];
  enrolledMssv?: string[];
}

export interface LecturerPayload {
  email: string;
  fullName: string;
  faculty: string;
  phone?: string;
}

export interface LecturerSecret {
  uid: string;
  email: string;
  tempPassword: string;
}

export interface RosterUploadResult {
  successCount: number;
  failedCount: number;
  failedRows: string[];
}

export interface StudentRosterRow {
  mssv: string;
  fullName?: string;
  className?: string;
}

export interface StudentRosterPreview {
  rows: StudentRosterRow[];
  failedRows: string[];
}

export type RosterUploadMode = "append" | "replace";

async function fetchAllPages<T>(path: string, params: Record<string, string | number | undefined> = {}) {
  const { data } = await apiClient.get<ApiEnvelope<PageResponse<T>>>(path, {
    params: { ...params, page: 0, size: 100 }
  });
  const firstPage = data.data;
  if (firstPage.totalPages <= 1) return firstPage;

  const pages = await Promise.all(
    Array.from({ length: firstPage.totalPages - 1 }, (_, index) =>
      apiClient.get<ApiEnvelope<PageResponse<T>>>(path, {
        params: { ...params, page: index + 1, size: 100 }
      })
    )
  );
  return {
    ...firstPage,
    items: [...firstPage.items, ...pages.flatMap((page) => page.data.data.items)]
  };
}

export async function fetchDashboardStats() {
  const { data } = await apiClient.get<ApiEnvelope<DashboardStats>>("/admin/dashboard/stats");
  return data.data;
}

export async function fetchCourses() {
  return fetchAllPages<CourseSummary>("/courses");
}

export async function fetchCourse(id: string) {
  const { data } = await apiClient.get<ApiEnvelope<CourseDetail>>(`/courses/${id}`);
  return data.data;
}

export async function fetchAdminUsers(role?: "LECTURER" | "STUDENT", search?: string) {
  return fetchAllPages<AdminUser>("/admin/users", { role, search });
}

export async function createCourse(payload: CoursePayload) {
  const { data } = await apiClient.post<ApiEnvelope<CourseSummary>>("/courses", payload);
  return data.data;
}

export async function updateCourse(id: string, payload: CoursePayload) {
  const { code: _code, enrolledClasses: _classes, enrolledMssv: _students, ...updates } = payload;
  const { data } = await apiClient.patch<ApiEnvelope<CourseSummary>>(`/courses/${id}`, updates);
  return data.data;
}

export async function archiveCourse(id: string) {
  const { data } = await apiClient.patch<ApiEnvelope<CourseSummary>>(`/courses/${id}`, { status: "archived" });
  return data.data;
}

export async function hardDeleteCourse(id: string) {
  await apiClient.delete(`/courses/${id}`);
}

export async function createLecturer(payload: LecturerPayload) {
  const { data } = await apiClient.post<ApiEnvelope<LecturerSecret>>("/admin/lecturers", payload);
  return data.data;
}

export async function setUserActive(uid: string, active: boolean) {
  const action = active ? "enable" : "disable";
  await apiClient.patch(`/admin/users/${uid}/${action}`);
}

export async function uploadStudentRoster(courseId: string, file: File, mode: RosterUploadMode = "append") {
  const form = new FormData();
  form.append("file", file);
  const { data } = await apiClient.post<ApiEnvelope<{ successCount: number; failedCount: number; failedRows: string[] | null }>>(
    `/admin/courses/${courseId}/upload-student-list`,
    form,
    { params: { mode } }
  );
  return { ...data.data, failedRows: data.data.failedRows ?? [] };
}

export async function previewStudentRoster(file: File) {
  const form = new FormData();
  form.append("file", file);
  const { data } = await apiClient.post<ApiEnvelope<StudentRosterPreview>>("/admin/student-list/preview", form);
  return { rows: data.data.rows ?? [], failedRows: data.data.failedRows ?? [] };
}

export async function importStudentRosterRows(courseId: string, rows: StudentRosterRow[], mode: RosterUploadMode = "append") {
  const { data } = await apiClient.post<ApiEnvelope<{ successCount: number; failedCount: number; failedRows: string[] | null }>>(
    `/admin/courses/${courseId}/student-list/import`,
    { rows },
    { params: { mode } }
  );
  return { ...data.data, failedRows: data.data.failedRows ?? [] };
}
