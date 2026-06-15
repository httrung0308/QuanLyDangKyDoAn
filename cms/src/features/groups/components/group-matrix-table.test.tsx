import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { describe, expect, it, vi } from "vitest";
import { GroupMatrixTable } from "./group-matrix-table";

describe("GroupMatrixTable", () => {
  it("shows binding state without offering manual approval for approved registrations", () => {
    render(<MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
      <GroupMatrixTable rows={[{
        id: "group-1", name: "Alpha", status: "registered", memberCount: 3,
        registrationStatus: "approved", topicId: "topic-1", topicTitle: "Power Grid"
      }]} loading={false} page={0} total={1} topicWorkspacePath="/lecturer/courses/course-1/topics"
      onPageChange={vi.fn()} onInspect={vi.fn()} />
    </MemoryRouter>);

    expect(screen.getByText("Power Grid")).toBeInTheDocument();
    expect(screen.queryByText(/duyệt đăng ký/i)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /duyệt đề xuất/i })).not.toBeInTheDocument();
  });

  it("links pending proposal binding back to the topic review workspace", () => {
    render(<MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
      <GroupMatrixTable rows={[{
        id: "group-2", name: "Beta", status: "forming", memberCount: 2,
        registrationStatus: "pending", topicId: "topic-2", topicTitle: "Custom Topic"
      }]} loading={false} page={0} total={1} topicWorkspacePath="/lecturer/courses/course-1/topics"
      onPageChange={vi.fn()} onInspect={vi.fn()} />
    </MemoryRouter>);

    expect(screen.getByRole("link", { name: "Duyệt đề xuất" })).toHaveAttribute(
      "href",
      "/lecturer/courses/course-1/topics?reviewTopic=topic-2"
    );
  });
});
