import { apiClient, type ApiEnvelope } from "../../../lib/http/api-client";

export interface DashboardFilters {
  semester?: string;
  academicYear?: string;
}

export interface DistributionItem {
  key: string;
  count: number;
}

export interface DashboardSummary {
  activeCourses: number;
  totalTopics: number;
  pendingCustomTopics: number;
  formingGroups: number;
  registeredGroups: number;
  topicStatusCounts: DistributionItem[];
  groupStatusCounts: DistributionItem[];
  registrationStatusCounts: DistributionItem[];
}

export interface DashboardCourse {
  courseId: string;
  courseCode: string;
  courseName: string;
  semester: string;
  academicYear: string;
  totalTopics: number;
  pendingCustomTopics: number;
  formingGroups: number;
  registeredGroups: number;
}

export interface CoursePage {
  items: DashboardCourse[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
}

export type ReportType = "topics" | "groups" | "roster";

export function dashboardParams(filters: DashboardFilters) {
  return Object.fromEntries(
    Object.entries(filters)
      .filter(([, value]) => Boolean(value?.trim()))
      .map(([key, value]) => [key, value?.trim()])
  ) as DashboardFilters;
}

export async function fetchDashboardSummary(filters: DashboardFilters) {
  const { data } = await apiClient.get<ApiEnvelope<DashboardSummary>>("/staff/dashboard/summary", {
    params: dashboardParams(filters)
  });
  return data.data;
}

export async function fetchDashboardCourses(filters: DashboardFilters, page = 0) {
  const { data } = await apiClient.get<ApiEnvelope<CoursePage>>("/staff/dashboard/courses", {
    params: { ...dashboardParams(filters), page, size: 10 }
  });
  return data.data;
}

export async function fetchCourseReport(courseId: string, type: ReportType) {
  const { data } = await apiClient.get<Blob>(`/staff/courses/${courseId}/exports/${type}`, {
    responseType: "blob"
  });
  return data;
}

export function saveReportFile(blob: Blob, courseId: string, type: ReportType) {
  const href = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = href;
  link.download = `${type}-${courseId}.xlsx`;
  link.click();
  URL.revokeObjectURL(href);
}
