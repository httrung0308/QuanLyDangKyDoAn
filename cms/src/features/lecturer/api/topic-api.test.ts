import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiClient } from "../../../lib/http/api-client";
import {
  addTopicAttachment,
  approveTopic,
  deleteTopic,
  fetchCourseTopics,
  importTopicRows,
  previewTopicsFromExcel,
  rejectTopic,
  uploadTopicsFromExcel
} from "./topic-api";

vi.mock("../../../lib/http/api-client", () => ({
  apiClient: { get: vi.fn(), post: vi.fn(), patch: vi.fn(), delete: vi.fn() }
}));

describe("lecturer topic API", () => {
  beforeEach(() => vi.clearAllMocks());

  it("maps topic queue filters to the course topic endpoint", async () => {
    vi.mocked(apiClient.get).mockResolvedValue({ data: { data: { items: [], totalPages: 1 } } });

    await fetchCourseTopics("course-1", {
      status: "pending", isCustom: true, hasCapacity: true, proposer: "Team Watt"
    });

    expect(apiClient.get).toHaveBeenCalledWith("/courses/course-1/topics", {
      params: { status: "pending", isCustom: true, hasCapacity: true, proposer: "Team Watt", page: 0, size: 10 }
    });
  });

  it("uses explicit approval, rejection and destructive cancellation contracts", async () => {
    vi.mocked(apiClient.patch).mockResolvedValue({ data: { data: { id: "topic-1" } } });
    vi.mocked(apiClient.delete).mockResolvedValue({ data: {} });

    await approveTopic("topic-1");
    await rejectTopic("topic-1", "Out of scope");
    await deleteTopic("topic-1", "Course retired");

    expect(apiClient.patch).toHaveBeenCalledWith("/topics/topic-1/approve");
    expect(apiClient.patch).toHaveBeenCalledWith("/topics/topic-1/reject", { reason: "Out of scope" });
    expect(apiClient.delete).toHaveBeenCalledWith("/topics/topic-1", { params: { reason: "Course retired" } });
  });

  it("writes only topic attachment metadata, never group documents", async () => {
    vi.mocked(apiClient.post).mockResolvedValue({ data: { data: { id: "attachment-1" } } });

    await addTopicAttachment("topic-1", {
      fileName: "brief.pdf",
      downloadUrl: "https://storage.googleapis.com/bucket/topics/topic-1/attachments/brief.pdf",
      storagePath: "topics/topic-1/attachments/brief.pdf",
      fileType: "pdf",
      sizeBytes: 1024
    });

    expect(apiClient.post).toHaveBeenCalledWith("/topics/topic-1/attachments/metadata", expect.any(Object));
    expect(apiClient.post).not.toHaveBeenCalledWith(expect.stringContaining("documents"), expect.anything());
  });

  it("uploads topic Excel files through the course topic endpoint", async () => {
    vi.mocked(apiClient.post).mockResolvedValue({
      data: { data: { successCount: 2, failedCount: 0, failedRows: null } }
    });

    const result = await uploadTopicsFromExcel("course-1", new File(["x"], "topics.xlsx"));

    expect(apiClient.post).toHaveBeenCalledWith("/courses/course-1/topics/upload", expect.any(FormData));
    expect(result.failedRows).toEqual([]);
  });

  it("previews and imports editable topic rows through course endpoints", async () => {
    vi.mocked(apiClient.post)
      .mockResolvedValueOnce({
        data: { data: { rows: [{ title: "Topic A", difficulty: "medium", maxGroups: 2 }], failedRows: null } }
      })
      .mockResolvedValueOnce({
        data: { data: { successCount: 1, failedCount: 0, failedRows: null } }
      });

    const preview = await previewTopicsFromExcel("course-1", new File(["x"], "topics.xlsx"));
    const result = await importTopicRows("course-1", preview.rows);

    expect(preview.failedRows).toEqual([]);
    expect(result.failedRows).toEqual([]);
    expect(apiClient.post).toHaveBeenNthCalledWith(1, "/courses/course-1/topics/preview-upload", expect.any(FormData));
    expect(apiClient.post).toHaveBeenNthCalledWith(
      2,
      "/courses/course-1/topics/import-rows",
      { rows: [{ title: "Topic A", difficulty: "medium", maxGroups: 2 }] }
    );
  });
});
