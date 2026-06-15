import { useMutation, useQuery } from "@tanstack/react-query";
import {
  fetchCourseReport,
  fetchDashboardCourses,
  fetchDashboardSummary,
  type DashboardFilters,
  type ReportType
} from "./dashboard-api";

export const dashboardKeys = {
  summary: (filters: DashboardFilters) => ["staff", "dashboard", filters] as const,
  courses: (filters: DashboardFilters, page: number) => ["staff", "dashboard-courses", filters, page] as const
};

export function useDashboardSummaryQuery(filters: DashboardFilters) {
  return useQuery({
    queryKey: dashboardKeys.summary(filters),
    queryFn: () => fetchDashboardSummary(filters)
  });
}

export function useDashboardCoursesQuery(filters: DashboardFilters, page: number) {
  return useQuery({
    queryKey: dashboardKeys.courses(filters, page),
    queryFn: () => fetchDashboardCourses(filters, page)
  });
}

export function useCourseReportMutation() {
  return useMutation({
    mutationFn: ({ courseId, type }: { courseId: string; type: ReportType }) =>
      fetchCourseReport(courseId, type)
  });
}
