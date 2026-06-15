import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { KpiCardGrid } from "./kpi-card-grid";
import { WorkflowAlertPanel } from "./workflow-alert-panel";

const summary = {
  activeCourses: 4,
  totalTopics: 18,
  pendingCustomTopics: 3,
  formingGroups: 5,
  registeredGroups: 9,
  topicStatusCounts: [],
  groupStatusCounts: [],
  registrationStatusCounts: []
};

describe("dashboard summary panels", () => {
  it("renders role-aware KPI cards from server aggregate values", () => {
    render(<KpiCardGrid summary={summary} role="lecturer" />);

    expect(screen.getByText("Khóa học phụ trách")).toBeInTheDocument();
    expect(screen.getByText("18")).toBeInTheDocument();
    expect(screen.getByText("3")).toBeInTheDocument();
    expect(screen.queryByText("Nhóm đã đăng ký")).not.toBeInTheDocument();
  });

  it("renders server-derived workflow alerts without recomputing rows", () => {
    render(<WorkflowAlertPanel summary={summary} />);

    expect(screen.getByText("3 đề tài tự đề xuất đang chờ duyệt")).toBeInTheDocument();
    expect(screen.getByText("5 nhóm vẫn đang lập nhóm")).toBeInTheDocument();
    expect(screen.getByText("9 nhóm đã đăng ký đề tài")).toBeInTheDocument();
  });
});
