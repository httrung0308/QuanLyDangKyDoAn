import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiClient } from "../../../lib/http/api-client";
import {
  archiveCourse,
  fetchAdminUsers,
  fetchCourses,
  fetchDashboardStats,
  hardDeleteCourse,
  importStudentRosterRows,
  previewStudentRoster,
  updateCourse,
  uploadStudentRoster
} from "./admin-api";

vi.mock("../../../lib/http/api-client", () => ({
  apiClient: { delete: vi.fn(), get: vi.fn(), patch: vi.fn(), post: vi.fn() }
}));

describe("admin api", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    vi.mocked(apiClient.patch).mockResolvedValue({ data: { data: {} } });
  });

  it("uses paths relative to the shared api/v1 base URL", async () => {
    vi.mocked(apiClient.get)
      .mockResolvedValueOnce({ data: { data: {} } })
      .mockResolvedValueOnce({ data: { data: { items: [], page: 0, totalPages: 1 } } })
      .mockResolvedValueOnce({ data: { data: { items: [], page: 0, totalPages: 1 } } });

    await fetchDashboardStats();
    await fetchCourses();
    await fetchAdminUsers("STUDENT");

    expect(apiClient.get).toHaveBeenNthCalledWith(1, "/admin/dashboard/stats");
    expect(apiClient.get).toHaveBeenNthCalledWith(2, "/courses", { params: { page: 0, size: 100 } });
    expect(apiClient.get).toHaveBeenNthCalledWith(3, "/admin/users", {
      params: { page: 0, role: "STUDENT", size: 100 }
    });
  });

  it("loads every server page needed for administrative selection", async () => {
    vi.mocked(apiClient.get)
      .mockResolvedValueOnce({ data: { data: { items: [{ id: "course-1" }], page: 0, totalPages: 2 } } })
      .mockResolvedValueOnce({ data: { data: { items: [{ id: "course-2" }], page: 1, totalPages: 2 } } });

    const response = await fetchCourses();

    expect(response.items).toHaveLength(2);
    expect(apiClient.get).toHaveBeenLastCalledWith("/courses", { params: { page: 1, size: 100 } });
  });

  it("normalizes a successful roster response with no failed rows", async () => {
    vi.mocked(apiClient.post).mockResolvedValue({
      data: { data: { successCount: 3, failedCount: 0, failedRows: null } }
    });

    const result = await uploadStudentRoster("course-1", new File(["x"], "roster.xlsx"));

    expect(result.failedRows).toEqual([]);
    expect(apiClient.post).toHaveBeenCalledWith(
      "/admin/courses/course-1/upload-student-list",
      expect.any(FormData),
      { params: { mode: "append" } }
    );
  });

  it("can request explicit roster replacement", async () => {
    vi.mocked(apiClient.post).mockResolvedValue({
      data: { data: { successCount: 1, failedCount: 0, failedRows: [] } }
    });

    await uploadStudentRoster("course-1", new File(["x"], "roster.xlsx"), "replace");

    expect(apiClient.post).toHaveBeenCalledWith(
      "/admin/courses/course-1/upload-student-list",
      expect.any(FormData),
      { params: { mode: "replace" } }
    );
  });

  it("previews and imports editable roster rows", async () => {
    vi.mocked(apiClient.post)
      .mockResolvedValueOnce({
        data: { data: { rows: [{ mssv: "SV001", fullName: "Nguyen Van A", className: "D20_TH01" }], failedRows: null } }
      })
      .mockResolvedValueOnce({
        data: { data: { successCount: 1, failedCount: 0, failedRows: null } }
      });

    const preview = await previewStudentRoster(new File(["x"], "roster.xlsx"));
    const result = await importStudentRosterRows("course-1", preview.rows, "replace");

    expect(preview.failedRows).toEqual([]);
    expect(result.failedRows).toEqual([]);
    expect(apiClient.post).toHaveBeenNthCalledWith(1, "/admin/student-list/preview", expect.any(FormData));
    expect(apiClient.post).toHaveBeenNthCalledWith(
      2,
      "/admin/courses/course-1/student-list/import",
      { rows: [{ mssv: "SV001", fullName: "Nguyen Van A", className: "D20_TH01" }] },
      { params: { mode: "replace" } }
    );
  });

  it("never sends immutable or roster replacement fields from the course editor", async () => {
    await updateCourse("course-1", {
      name: "Capstone",
      code: "CAP101",
      semester: "Spring",
      academicYear: "2025-2026",
      faculty: "Computer Science",
      allowCustomTopic: true,
      lecturerIds: ["lecturer-1"],
      enrolledClasses: ["C01"],
      enrolledMssv: ["SV001"]
    });

    expect(apiClient.patch).toHaveBeenCalledWith("/courses/course-1", {
      name: "Capstone",
      semester: "Spring",
      academicYear: "2025-2026",
      faculty: "Computer Science",
      allowCustomTopic: true,
      lecturerIds: ["lecturer-1"]
    });
  });

  it("supports soft archive and hard delete course actions", async () => {
    await archiveCourse("course-1");
    await hardDeleteCourse("course-1");

    expect(apiClient.patch).toHaveBeenCalledWith("/courses/course-1", { status: "archived" });
    expect(apiClient.delete).toHaveBeenCalledWith("/courses/course-1");
  });
});
