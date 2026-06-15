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

export interface LecturerCourse {
  id: string;
  name: string;
  code: string;
  semester: string;
  academicYear: string;
  allowCustomTopic: boolean;
}

export interface TopicCourseDetail extends LecturerCourse {
  lecturerIds: string[];
}

export interface TopicSummary {
  id: string;
  courseId: string;
  title: string;
  difficulty: string;
  maxGroups: number;
  currentGroups: number;
  lecturerId: string;
  isCustom: boolean;
  proposingGroupName?: string;
  status: string;
}

export interface TopicAttachment {
  id: string;
  topicId: string;
  fileName: string;
  downloadUrl: string;
  storagePath: string;
  fileType: string;
  sizeBytes: number;
}

export interface TopicDetail extends TopicSummary {
  description?: string;
  technologies: string[];
  rejectionReason?: string;
  attachments: TopicAttachment[];
}

export interface TopicPayload {
  title: string;
  description?: string;
  technologies?: string[];
  difficulty: string;
  maxGroups: number;
  lecturerId?: string;
}

export interface TopicImportResult {
  successCount: number;
  failedCount: number;
  failedRows: string[];
}

export interface TopicImportRow {
  title: string;
  description?: string;
  technologies?: string;
  difficulty: string;
  maxGroups: number;
}

export interface TopicImportPreview {
  rows: TopicImportRow[];
  failedRows: string[];
}

export interface AttachmentPayload {
  fileName: string;
  downloadUrl: string;
  storagePath: string;
  fileType: string;
  sizeBytes: number;
}

export interface TopicFilters {
  status?: string;
  isCustom?: boolean;
  hasCapacity?: boolean;
  proposer?: string;
  page?: number;
  size?: number;
}

async function fetchAllPages<T>(path: string, params: Record<string, string | number | undefined> = {}) {
  const { data } = await apiClient.get<ApiEnvelope<PageResponse<T>>>(path, {
    params: { ...params, page: 0, size: 100 }
  });
  const first = data.data;
  if (first.totalPages <= 1) return first;
  const remaining = await Promise.all(Array.from({ length: first.totalPages - 1 }, (_, index) =>
    apiClient.get<ApiEnvelope<PageResponse<T>>>(path, { params: { ...params, page: index + 1, size: 100 } })));
  return { ...first, items: [...first.items, ...remaining.flatMap((response) => response.data.data.items)] };
}

export function fetchLecturerCourses() {
  return fetchAllPages<LecturerCourse>("/courses");
}

export async function fetchTopicCourse(courseId: string) {
  const { data } = await apiClient.get<ApiEnvelope<TopicCourseDetail>>(`/courses/${courseId}`);
  return data.data;
}

export async function fetchCourseTopics(courseId: string, filters: TopicFilters = {}) {
  const { data } = await apiClient.get<ApiEnvelope<PageResponse<TopicSummary>>>(`/courses/${courseId}/topics`, {
    params: { ...filters, page: filters.page ?? 0, size: filters.size ?? 10 }
  });
  return data.data;
}

export async function fetchTopic(topicId: string) {
  const { data } = await apiClient.get<ApiEnvelope<TopicDetail>>(`/topics/${topicId}`);
  return data.data;
}

export async function createTopic(courseId: string, payload: TopicPayload) {
  const { data } = await apiClient.post<ApiEnvelope<TopicDetail>>(`/courses/${courseId}/topics`, payload);
  return data.data;
}

export async function uploadTopicsFromExcel(courseId: string, file: File) {
  const form = new FormData();
  form.append("file", file);
  const { data } = await apiClient.post<ApiEnvelope<TopicImportResult>>(`/courses/${courseId}/topics/upload`, form);
  return { ...data.data, failedRows: data.data.failedRows ?? [] };
}

export async function previewTopicsFromExcel(courseId: string, file: File) {
  const form = new FormData();
  form.append("file", file);
  const { data } = await apiClient.post<ApiEnvelope<TopicImportPreview>>(`/courses/${courseId}/topics/preview-upload`, form);
  return { rows: data.data.rows ?? [], failedRows: data.data.failedRows ?? [] };
}

export async function importTopicRows(courseId: string, rows: TopicImportRow[]) {
  const { data } = await apiClient.post<ApiEnvelope<TopicImportResult>>(`/courses/${courseId}/topics/import-rows`, { rows });
  return { ...data.data, failedRows: data.data.failedRows ?? [] };
}

export async function updateTopic(topicId: string, payload: TopicPayload) {
  const { lecturerId: _lecturerId, ...updates } = payload;
  const { data } = await apiClient.patch<ApiEnvelope<TopicDetail>>(`/topics/${topicId}`, updates);
  return data.data;
}

export async function approveTopic(topicId: string) {
  const { data } = await apiClient.patch<ApiEnvelope<TopicDetail>>(`/topics/${topicId}/approve`);
  return data.data;
}

export async function rejectTopic(topicId: string, reason: string) {
  const { data } = await apiClient.patch<ApiEnvelope<TopicDetail>>(`/topics/${topicId}/reject`, { reason });
  return data.data;
}

export function deleteTopic(topicId: string, reason?: string) {
  return apiClient.delete(`/topics/${topicId}`, { params: { reason } });
}

export async function addTopicAttachment(topicId: string, payload: AttachmentPayload) {
  const { data } = await apiClient.post<ApiEnvelope<TopicAttachment>>(`/topics/${topicId}/attachments/metadata`, payload);
  return data.data;
}

export function deleteTopicAttachment(attachmentId: string) {
  return apiClient.delete(`/topic-attachments/${attachmentId}`);
}
