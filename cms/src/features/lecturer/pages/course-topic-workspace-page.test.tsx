import { act, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { CourseTopicWorkspacePage } from "./course-topic-workspace-page";

const save = vi.fn().mockResolvedValue({});
let topicDetail: { data?: { status: string; isCustom: boolean }; isError: boolean } = { data: undefined, isError: false };

vi.mock("../api/use-topic-queries", () => ({
  useCourseTopicsQuery: () => ({ data: { items: [], totalElements: 0 }, isLoading: false, isError: false }),
  useTopicCourseQuery: () => ({ data: { lecturerIds: ["lecturer-1"] } }),
  useTopicDetailQuery: () => topicDetail,
  useSaveTopicMutation: () => ({ mutateAsync: save, isPending: false }),
  useApproveTopicMutation: () => ({ mutateAsync: vi.fn(), isPending: false, isError: false }),
  useRejectTopicMutation: () => ({ mutateAsync: vi.fn(), isPending: false, isError: false }),
  useDeleteTopicMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useTopicExcelUploadMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useTopicExcelPreviewMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useTopicRowsImportMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useTopicTemplateDownloadMutation: () => ({ mutateAsync: vi.fn(), isPending: false }),
  useAttachmentMutations: () => ({ add: { mutateAsync: vi.fn(), isPending: false }, remove: { mutateAsync: vi.fn(), isPending: false } })
}));

vi.mock("../components/topic-form-drawer", () => ({
  TopicFormDrawer: ({ open, onSave }: { open: boolean; onSave: (payload: object) => Promise<unknown> }) =>
    open ? <button onClick={() => void onSave({ title: "Admin topic", difficulty: "medium", maxGroups: 1 })}>Submit topic</button> : null
}));
vi.mock("../components/custom-topic-review-panel", () => ({ CustomTopicReviewPanel: () => null }));
vi.mock("../components/topic-delete-modal", () => ({ TopicDeleteModal: () => null }));
vi.mock("../components/topic-attachment-manager", () => ({ TopicAttachmentManager: () => null }));
vi.mock("../components/topic-excel-upload-modal", () => ({
  TopicExcelUploadModal: ({ open }: { open: boolean }) => open ? <div>Upload modal opened</div> : null
}));

describe("CourseTopicWorkspacePage", () => {
  beforeEach(() => {
    save.mockClear();
    topicDetail = { data: undefined, isError: false };
  });

  it("creates an admin topic for the course assigned lecturer", async () => {
    render(
      <MemoryRouter initialEntries={["/admin/courses/course-1/topics"]}
        future={{ v7_startTransition: true, v7_relativeSplatPath: true }}>
        <Routes>
          <Route path="/admin/courses/:courseId/topics" element={<CourseTopicWorkspacePage role="admin" />} />
        </Routes>
      </MemoryRouter>
    );

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Tạo đề tài" }));
    });
    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Submit topic" }));
    });

    expect(save).toHaveBeenCalledWith({
      topicId: undefined,
      payload: expect.objectContaining({ title: "Admin topic", lecturerId: "lecturer-1" })
    });
  });

  it("explains when a linked group proposal no longer requires review", () => {
    topicDetail = { data: { status: "approved", isCustom: true }, isError: false };
    render(
      <MemoryRouter initialEntries={["/admin/courses/course-1/topics?reviewTopic=topic-1"]}
        future={{ v7_startTransition: true, v7_relativeSplatPath: true }}>
        <Routes>
          <Route path="/admin/courses/:courseId/topics" element={<CourseTopicWorkspacePage role="admin" />} />
        </Routes>
      </MemoryRouter>
    );
    expect(screen.getByText("Đề xuất này không còn cần xét duyệt.")).toBeInTheDocument();
  });

  it("opens the topic Excel upload modal from lecturer workspace", () => {
    render(
      <MemoryRouter initialEntries={["/lecturer/courses/course-1/topics"]}
        future={{ v7_startTransition: true, v7_relativeSplatPath: true }}>
        <Routes>
          <Route path="/lecturer/courses/:courseId/topics" element={<CourseTopicWorkspacePage role="lecturer" />} />
        </Routes>
      </MemoryRouter>
    );

    fireEvent.click(screen.getByRole("button", { name: "Upload đề tài" }));

    expect(screen.getByText("Upload modal opened")).toBeInTheDocument();
  });
});
