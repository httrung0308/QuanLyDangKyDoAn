import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { describe, expect, it, vi } from "vitest";
import { CourseManagementPage } from "./course-management-page";

let resolveDetail: ((detail: object) => void) | undefined;
const saveCourse = vi.fn();
const archiveCourse = vi.fn();
const hardDeleteCourse = vi.fn();

vi.mock("../api/use-admin-queries", () => ({
  useCoursesQuery: () => ({
    data: { items: [{ id: "course-1", code: "CAP101", name: "Capstone", semester: "Spring", academicYear: "2025-2026", faculty: "CS", status: "active", allowCustomTopic: false, lecturerCount: 0 }] },
    isLoading: false,
    isError: false
  }),
  useLecturersQuery: () => ({ data: { items: [] }, isError: false }),
  useSaveCourseMutation: () => ({ mutate: saveCourse, isPending: false }),
  useArchiveCourseMutation: () => ({ mutate: archiveCourse, isPending: false }),
  useHardDeleteCourseMutation: () => ({ mutate: hardDeleteCourse, isPending: false }),
  useRosterUploadMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useRosterPreviewMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useRosterImportRowsMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useCourseDetailMutation: () => ({
    isPending: false,
    mutate: (_id: string, options: { onSuccess: (detail: object) => void }) => {
      resolveDetail = options.onSuccess;
    }
  })
}));

vi.mock("../components/course-editor-drawer", () => ({
  CourseEditorDrawer: ({ open, course, onSave }: { open: boolean; course?: { id: string }; onSave: (value: object) => void }) =>
    open ? (
      <>
        <div>{course ? `editing-${course.id}` : "creating"}</div>
        <button onClick={() => onSave({ code: "NEW" })}>Submit</button>
      </>
    ) : null
}));

vi.mock("../components/student-roster-upload-modal", () => ({
  StudentRosterUploadModal: () => null
}));

describe("CourseManagementPage", () => {
  beforeEach(() => {
    saveCourse.mockClear();
    archiveCourse.mockClear();
    hardDeleteCourse.mockClear();
  });

  it("ignores an earlier edit response after create mode is opened", () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <CourseManagementPage />
      </MemoryRouter>
    );

    fireEvent.click(screen.getByRole("button", { name: "Sửa" }));
    fireEvent.click(screen.getByRole("button", { name: "Tạo môn học" }));
    act(() => resolveDetail?.({ id: "course-1" }));

    expect(screen.getByText("creating")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Submit" }));
    expect(saveCourse).toHaveBeenCalledWith(
      { id: undefined, payload: { code: "NEW" } },
      expect.any(Object)
    );
  });

  it("offers separate soft archive and hard delete actions", async () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <CourseManagementPage />
      </MemoryRouter>
    );

    fireEvent.click(screen.getByRole("button", { name: "Kết thúc" }));
    fireEvent.click(await screen.findByRole("button", { name: "Xác nhận" }));
    expect(archiveCourse).toHaveBeenCalledWith("course-1");

    fireEvent.click(screen.getByRole("button", { name: "Xóa vĩnh viễn" }));
    const deleteButtons = await screen.findAllByRole("button", { name: "Xóa vĩnh viễn" });
    fireEvent.click(deleteButtons[deleteButtons.length - 1]);

    await waitFor(() => expect(hardDeleteCourse).toHaveBeenCalledWith("course-1"));
  });
});
