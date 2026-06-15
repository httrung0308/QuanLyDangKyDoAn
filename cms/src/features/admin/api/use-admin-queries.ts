import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  archiveCourse,
  createCourse,
  fetchAdminUsers,
  fetchCourse,
  fetchCourses,
  fetchDashboardStats,
  hardDeleteCourse,
  importStudentRosterRows,
  previewStudentRoster,
  setUserActive,
  updateCourse,
  uploadStudentRoster,
  type AdminUser,
  type CoursePayload,
  type PageResponse,
  type RosterUploadMode,
  type StudentRosterRow
} from "./admin-api";

export const adminKeys = {
  stats: ["admin", "stats"] as const,
  courses: ["admin", "courses"] as const,
  lecturers: (search = "") => ["admin", "users", "lecturers", search] as const,
  students: ["admin", "users", "students"] as const
};

export function useAdminStatsQuery() {
  return useQuery({ queryKey: adminKeys.stats, queryFn: fetchDashboardStats });
}

export function useCoursesQuery() {
  return useQuery({ queryKey: adminKeys.courses, queryFn: fetchCourses });
}

export function useCourseDetailMutation() {
  return useMutation({ mutationFn: (id: string) => fetchCourse(id) });
}

export function useLecturersQuery(search = "") {
  return useQuery({ queryKey: adminKeys.lecturers(search), queryFn: () => fetchAdminUsers("LECTURER", search) });
}

export function useStudentsQuery() {
  return useQuery({ queryKey: adminKeys.students, queryFn: () => fetchAdminUsers("STUDENT") });
}

export function useSaveCourseMutation() {
  const client = useQueryClient();
  return useMutation({
    mutationFn: ({ id, payload }: { id?: string; payload: CoursePayload }) =>
      id ? updateCourse(id, payload) : createCourse(payload),
    onSuccess: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: adminKeys.courses }),
        client.invalidateQueries({ queryKey: adminKeys.stats })
      ]);
    }
  });
}

export function useArchiveCourseMutation() {
  const client = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => archiveCourse(id),
    onSuccess: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: adminKeys.courses }),
        client.invalidateQueries({ queryKey: adminKeys.stats })
      ]);
    }
  });
}

export function useHardDeleteCourseMutation() {
  const client = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => hardDeleteCourse(id),
    onSuccess: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: adminKeys.courses }),
        client.invalidateQueries({ queryKey: adminKeys.stats })
      ]);
    }
  });
}

export function useSetUserActiveMutation() {
  const client = useQueryClient();
  return useMutation({
    mutationFn: ({ uid, active }: { uid: string; active: boolean }) => setUserActive(uid, active),
    onMutate: async ({ uid, active }) => {
      await Promise.all([
        client.cancelQueries({ queryKey: adminKeys.students }),
        client.cancelQueries({ queryKey: adminKeys.lecturers() })
      ]);
      const lecturers = client.getQueryData<PageResponse<AdminUser>>(adminKeys.lecturers());
      const students = client.getQueryData<PageResponse<AdminUser>>(adminKeys.students);
      const updatePage = (page?: PageResponse<AdminUser>) => page && ({
        ...page,
        items: page.items.map((user) => user.id === uid ? { ...user, isActive: active } : user)
      });
      client.setQueryData(adminKeys.lecturers(), updatePage(lecturers));
      client.setQueryData(adminKeys.students, updatePage(students));
      return { lecturers, students };
    },
    onError: (_error, _variables, context) => {
      client.setQueryData(adminKeys.lecturers(), context?.lecturers);
      client.setQueryData(adminKeys.students, context?.students);
    },
    onSettled: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: adminKeys.students }),
        client.invalidateQueries({ queryKey: adminKeys.lecturers() })
      ]);
    }
  });
}

export function useRosterUploadMutation() {
  const client = useQueryClient();
  return useMutation({
    mutationFn: ({ courseId, file, mode }: { courseId: string; file: File; mode: RosterUploadMode }) =>
      uploadStudentRoster(courseId, file, mode),
    onSuccess: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: adminKeys.students }),
        client.invalidateQueries({ queryKey: adminKeys.stats })
      ]);
    }
  });
}

export function useRosterPreviewMutation() {
  return useMutation({ mutationFn: (file: File) => previewStudentRoster(file) });
}

export function useRosterImportRowsMutation() {
  const client = useQueryClient();
  return useMutation({
    mutationFn: ({ courseId, rows, mode }: { courseId: string; rows: StudentRosterRow[]; mode: RosterUploadMode }) =>
      importStudentRosterRows(courseId, rows, mode),
    onSuccess: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: adminKeys.students }),
        client.invalidateQueries({ queryKey: adminKeys.stats })
      ]);
    }
  });
}
