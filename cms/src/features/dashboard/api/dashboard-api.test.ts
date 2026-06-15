import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiClient } from "../../../lib/http/api-client";
import { fetchDashboardCourses, fetchDashboardSummary, fetchCourseReport } from "./dashboard-api";

vi.mock("../../../lib/http/api-client", () => ({
  apiClient: { get: vi.fn() }
}));

describe("dashboard api", () => {
  beforeEach(() => vi.clearAllMocks());

  it("uses the same academic filters for role summary and the visible course slice", async () => {
    vi.mocked(apiClient.get).mockResolvedValue({ data: { data: { items: [] } } });
    const filters = { semester: "Spring", academicYear: "2025-2026" };

    await fetchDashboardSummary(filters);
    await fetchDashboardCourses(filters, 2);

    expect(apiClient.get).toHaveBeenNthCalledWith(1, "/staff/dashboard/summary", { params: filters });
    expect(apiClient.get).toHaveBeenNthCalledWith(2, "/staff/dashboard/courses", {
      params: { ...filters, page: 2, size: 10 }
    });
  });

  it("downloads an export through the staff report boundary for the selected course", async () => {
    vi.mocked(apiClient.get).mockResolvedValue({ data: new Blob() });

    await fetchCourseReport("course-7", "groups");

    expect(apiClient.get).toHaveBeenCalledWith("/staff/courses/course-7/exports/groups", {
      responseType: "blob"
    });
  });
});
