import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiClient } from "../../../lib/http/api-client";
import { fetchCourseGroups, fetchGroupAudit, fetchUngroupedStudents } from "./group-oversight-api";

vi.mock("../../../lib/http/api-client", () => ({
  apiClient: { get: vi.fn() }
}));

describe("group oversight api", () => {
  beforeEach(() => vi.clearAllMocks());

  it("uses bounded staff group and ungrouped roster projections", async () => {
    vi.mocked(apiClient.get).mockResolvedValue({ data: { data: { items: [] } } });

    await fetchCourseGroups("course-1", 2);
    await fetchUngroupedStudents("course-1", 1);

    expect(apiClient.get).toHaveBeenNthCalledWith(1, "/staff/courses/course-1/groups", {
      params: { page: 2, size: 10 }
    });
    expect(apiClient.get).toHaveBeenNthCalledWith(2, "/staff/courses/course-1/ungrouped-students", {
      params: { page: 1, size: 10 }
    });
  });

  it("loads audit detail through the staff boundary only", async () => {
    vi.mocked(apiClient.get).mockResolvedValue({ data: { data: {} } });

    await fetchGroupAudit("course-1", "group-1");

    expect(apiClient.get).toHaveBeenCalledWith("/staff/courses/course-1/groups/group-1");
    expect(apiClient.get).not.toHaveBeenCalledWith(expect.stringContaining("/documents"));
  });
});
