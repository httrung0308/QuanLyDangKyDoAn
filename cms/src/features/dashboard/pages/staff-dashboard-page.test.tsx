import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { message } from "antd";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { StaffDashboardPage } from "./staff-dashboard-page";

let summaryFilters: object | undefined;
let courseFilters: object | undefined;
let visibleCourses: object[];
let summaryError: boolean;
const mutateAsync = vi.fn();

vi.mock("../api/use-dashboard-queries", () => ({
  useDashboardSummaryQuery: (filters: object) => {
    summaryFilters = filters;
    return { data: { activeCourses: 1, totalTopics: 2, pendingCustomTopics: 0, formingGroups: 0, registeredGroups: 1, topicStatusCounts: [], groupStatusCounts: [], registrationStatusCounts: [] }, isLoading: false, isError: summaryError };
  },
  useDashboardCoursesQuery: (filters: object) => {
    courseFilters = filters;
    return { data: { items: visibleCourses, page: 0, totalElements: visibleCourses.length }, isLoading: false, isError: false };
  },
  useCourseReportMutation: () => ({ mutateAsync, isPending: false })
}));

vi.mock("../components/workflow-distribution-chart", () => ({
  WorkflowDistributionChart: () => <div>Server chart</div>
}));

vi.mock("../api/dashboard-api", () => ({
  saveReportFile: vi.fn()
}));

describe("StaffDashboardPage", () => {
  beforeEach(() => {
    summaryFilters = undefined;
    courseFilters = undefined;
    visibleCourses = [];
    summaryError = false;
    mutateAsync.mockReset();
  });

  it("renders the dashboard without academic filters", async () => {
    render(<StaffDashboardPage role="lecturer" />);

    expect(screen.queryByLabelText("Học kỳ")).not.toBeInTheDocument();
    expect(screen.queryByLabelText("Năm học")).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Áp dụng" })).not.toBeInTheDocument();

    expect(screen.getByText("Bảng điều hành giảng viên")).toBeInTheDocument();
    await waitFor(() => {
      expect(summaryFilters).toEqual({});
      expect(courseFilters).toEqual({});
    });
  });

  it("clears report selection when the filtered visible slice becomes empty", async () => {
    visibleCourses = [{
      courseId: "course-1", courseCode: "CAP101", courseName: "Capstone", semester: "Spring",
      academicYear: "2025-2026", totalTopics: 2, pendingCustomTopics: 0, formingGroups: 0, registeredGroups: 1
    }];
    const { rerender } = render(<StaffDashboardPage role="admin" />);

    await waitFor(() => expect(screen.getByRole("button", { name: "Xuất Nhóm" })).toBeEnabled());
    visibleCourses = [];
    rerender(<StaffDashboardPage role="admin" />);

    await waitFor(() => expect(screen.getByRole("button", { name: "Xuất Nhóm" })).toBeDisabled());
  });

  it("reports a download error when an export request fails", async () => {
    visibleCourses = [{
      courseId: "course-1", courseCode: "CAP101", courseName: "Capstone", semester: "Spring",
      academicYear: "2025-2026", totalTopics: 2, pendingCustomTopics: 0, formingGroups: 0, registeredGroups: 1
    }];
    mutateAsync.mockRejectedValueOnce(new Error("download failed"));
    const error = vi.spyOn(message, "error").mockImplementation(() => undefined as never);
    render(<StaffDashboardPage role="admin" />);

    await waitFor(() => expect(screen.getByRole("button", { name: "Xuất Đề tài" })).toBeEnabled());
    fireEvent.click(screen.getByRole("button", { name: "Xuất Đề tài" }));

    await waitFor(() => expect(error).toHaveBeenCalledWith("Không thể tải báo cáo"));
    error.mockRestore();
  });

  it("does not render zero-value summary panels when the summary request fails", () => {
    summaryError = true;
    render(<StaffDashboardPage role="lecturer" />);

    expect(screen.getByText("Không thể tải dữ liệu tổng quan")).toBeInTheDocument();
    expect(screen.queryByText("Không có cảnh báo quy trình")).not.toBeInTheDocument();
    expect(screen.queryByText("Khóa học phụ trách")).not.toBeInTheDocument();
  });
});
