import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  addTopicAttachment,
  approveTopic,
  createTopic,
  deleteTopic,
  deleteTopicAttachment,
  fetchCourseTopics,
  fetchLecturerCourses,
  fetchTopicCourse,
  fetchTopic,
  importTopicRows,
  previewTopicsFromExcel,
  rejectTopic,
  updateTopic,
  uploadTopicsFromExcel,
  type TopicFilters,
  type TopicPayload,
  type TopicAttachment,
  type TopicImportRow
} from "./topic-api";
import { buildTopicTemplateWorkbook } from "./topic-template-workbook";
import { deleteTopicSupportingFile, uploadTopicSupportingFile } from "./topic-storage";

export const topicKeys = {
  courses: ["lecturer", "courses"] as const,
  course: (courseId: string) => ["course", courseId] as const,
  list: (courseId: string, filters?: TopicFilters) => ["topics", courseId, filters ?? {}] as const,
  detail: (topicId: string) => ["topic", topicId] as const
};

export function useLecturerCoursesQuery() {
  return useQuery({ queryKey: topicKeys.courses, queryFn: fetchLecturerCourses });
}

export function useTopicCourseQuery(courseId: string) {
  return useQuery({ queryKey: topicKeys.course(courseId), queryFn: () => fetchTopicCourse(courseId), enabled: !!courseId });
}

export function useCourseTopicsQuery(courseId: string, filters: TopicFilters = {}) {
  return useQuery({ queryKey: topicKeys.list(courseId, filters), queryFn: () => fetchCourseTopics(courseId, filters), enabled: !!courseId });
}

export function useTopicDetailQuery(topicId?: string) {
  return useQuery({ queryKey: topicKeys.detail(topicId ?? ""), queryFn: () => fetchTopic(topicId!), enabled: !!topicId });
}

function useRefreshCourse(courseId: string) {
  const client = useQueryClient();
  return async (topicId?: string) => {
    const keys = [client.invalidateQueries({ queryKey: ["topics", courseId] })];
    if (topicId) keys.push(client.invalidateQueries({ queryKey: topicKeys.detail(topicId) }));
    await Promise.all(keys);
  };
}

export function useSaveTopicMutation(courseId: string) {
  const refresh = useRefreshCourse(courseId);
  return useMutation({
    mutationFn: ({ topicId, payload }: { topicId?: string; payload: TopicPayload }) =>
      topicId ? updateTopic(topicId, payload) : createTopic(courseId, payload),
    onSuccess: (topic) => refresh(topic.id)
  });
}

export function useTopicExcelUploadMutation(courseId: string) {
  const refresh = useRefreshCourse(courseId);
  return useMutation({
    mutationFn: (file: File) => uploadTopicsFromExcel(courseId, file),
    onSuccess: () => refresh()
  });
}

export function useTopicExcelPreviewMutation(courseId: string) {
  return useMutation({
    mutationFn: (file: File) => previewTopicsFromExcel(courseId, file)
  });
}

export function useTopicRowsImportMutation(courseId: string) {
  const refresh = useRefreshCourse(courseId);
  return useMutation({
    mutationFn: (rows: TopicImportRow[]) => importTopicRows(courseId, rows),
    onSuccess: () => refresh()
  });
}

export function useTopicTemplateDownloadMutation(courseId: string) {
  return useMutation({
    mutationFn: async () => {
      const blob = buildTopicTemplateWorkbook();
      const url = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;
      link.download = `mau-upload-de-tai-${courseId || "course"}.xlsx`;
      link.click();
      URL.revokeObjectURL(url);
    }
  });
}

export function useApproveTopicMutation(courseId: string) {
  const refresh = useRefreshCourse(courseId);
  return useMutation({ mutationFn: approveTopic, onSuccess: (topic) => refresh(topic.id) });
}

export function useRejectTopicMutation(courseId: string) {
  const refresh = useRefreshCourse(courseId);
  return useMutation({
    mutationFn: ({ topicId, reason }: { topicId: string; reason: string }) => rejectTopic(topicId, reason),
    onSuccess: (topic) => refresh(topic.id)
  });
}

export function useDeleteTopicMutation(courseId: string) {
  const refresh = useRefreshCourse(courseId);
  return useMutation({
    mutationFn: ({ topicId, reason }: { topicId: string; reason?: string }) => deleteTopic(topicId, reason),
    onSuccess: () => refresh()
  });
}

export function useAttachmentMutations(courseId: string, topicId: string) {
  const refresh = useRefreshCourse(courseId);
  const add = useMutation({
    mutationFn: async (file: File) => {
      const payload = await uploadTopicSupportingFile(topicId, file);
      try {
        return await addTopicAttachment(topicId, payload);
      } catch (error) {
        await deleteTopicSupportingFile(payload.storagePath).catch(() => undefined);
        throw error;
      }
    },
    onSuccess: () => refresh(topicId)
  });
  const remove = useMutation({
    mutationFn: async (attachment: TopicAttachment) => {
      const result = await deleteTopicAttachment(attachment.id);
      // Backend authorization owns deletion; storage cleanup cannot reintroduce removed metadata.
      await deleteTopicSupportingFile(attachment.storagePath).catch(() => undefined);
      return result;
    },
    onSuccess: () => refresh(topicId)
  });
  return { add, remove };
}
