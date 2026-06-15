import { apiClient, type ApiEnvelope } from "../../../lib/http/api-client";

export interface PageResponse<T> {
  items: T[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
}

export interface WorkflowOverview {
  courseId: string;
  courseName: string;
  courseCode: string;
  pendingCustomTopics: number;
  formingGroups: number;
  registeredGroups: number;
}

export interface GroupAuditRow {
  id: string;
  name: string;
  leaderDisplayName?: string;
  status: string;
  memberCount: number;
  registrationStatus?: string;
  topicId?: string;
  topicTitle?: string;
}

export interface GroupMemberAudit {
  userId: string;
  displayName?: string;
  mssv?: string;
  role: string;
}

export interface GroupRegistrationAudit {
  id: string;
  topicId: string;
  topicTitle?: string;
  status: string;
  rejectionReason?: string;
}

export interface GroupAuditDetail {
  id: string;
  name: string;
  leaderDisplayName?: string;
  status: string;
  members: GroupMemberAudit[];
  registrationHistory: GroupRegistrationAudit[];
}

export interface UngroupedStudent {
  userId?: string;
  mssv: string;
  displayName: string;
  active: boolean;
}

export async function fetchCourseWorkflow(courseId: string) {
  const { data } = await apiClient.get<ApiEnvelope<WorkflowOverview>>(`/staff/courses/${courseId}/workflow`);
  return data.data;
}

export async function fetchCourseGroups(courseId: string, page = 0) {
  const { data } = await apiClient.get<ApiEnvelope<PageResponse<GroupAuditRow>>>(`/staff/courses/${courseId}/groups`, {
    params: { page, size: 10 }
  });
  return data.data;
}

export async function fetchGroupAudit(courseId: string, groupId: string) {
  const { data } = await apiClient.get<ApiEnvelope<GroupAuditDetail>>(`/staff/courses/${courseId}/groups/${groupId}`);
  return data.data;
}

export async function fetchUngroupedStudents(courseId: string, page = 0) {
  const { data } = await apiClient.get<ApiEnvelope<PageResponse<UngroupedStudent>>>(
    `/staff/courses/${courseId}/ungrouped-students`,
    { params: { page, size: 10 } }
  );
  return data.data;
}
