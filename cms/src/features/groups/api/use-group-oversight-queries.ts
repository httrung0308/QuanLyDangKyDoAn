import { useQuery } from "@tanstack/react-query";
import {
  fetchCourseGroups,
  fetchCourseWorkflow,
  fetchGroupAudit,
  fetchUngroupedStudents
} from "./group-oversight-api";

export const groupOversightKeys = {
  workflow: (courseId: string) => ["staff", "course-workflow", courseId] as const,
  groups: (courseId: string, page: number) => ["staff", "course-groups", courseId, page] as const,
  detail: (courseId: string, groupId: string) => ["staff", "group-detail", courseId, groupId] as const,
  ungrouped: (courseId: string, page: number) => ["staff", "ungrouped", courseId, page] as const
};

export function useCourseWorkflowQuery(courseId: string) {
  return useQuery({
    queryKey: groupOversightKeys.workflow(courseId),
    queryFn: () => fetchCourseWorkflow(courseId),
    enabled: !!courseId
  });
}

export function useCourseGroupsQuery(courseId: string, page: number) {
  return useQuery({
    queryKey: groupOversightKeys.groups(courseId, page),
    queryFn: () => fetchCourseGroups(courseId, page),
    enabled: !!courseId
  });
}

export function useGroupAuditQuery(courseId: string, groupId?: string) {
  return useQuery({
    queryKey: groupOversightKeys.detail(courseId, groupId ?? ""),
    queryFn: () => fetchGroupAudit(courseId, groupId!),
    enabled: !!courseId && !!groupId
  });
}

export function useUngroupedStudentsQuery(courseId: string, page: number) {
  return useQuery({
    queryKey: groupOversightKeys.ungrouped(courseId, page),
    queryFn: () => fetchUngroupedStudents(courseId, page),
    enabled: !!courseId
  });
}
