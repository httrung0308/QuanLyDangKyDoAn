import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { CustomTopicReviewPanel } from "./custom-topic-review-panel";

const topic = {
  id: "topic-1",
  courseId: "course-1",
  title: "Battery monitoring",
  difficulty: "medium",
  maxGroups: 1,
  currentGroups: 0,
  lecturerId: "lecturer-1",
  isCustom: true,
  proposingGroupName: "Team Watt",
  status: "pending"
};

describe("CustomTopicReviewPanel", () => {
  it("approves a pending custom topic", () => {
    const onApprove = vi.fn();
    render(<CustomTopicReviewPanel topics={[topic]} onApprove={onApprove} onReject={vi.fn()} />);
    fireEvent.click(screen.getByRole("button", { name: "Duyệt" }));
    expect(onApprove).toHaveBeenCalledWith("topic-1");
  });

  it("requires a reason before rejecting a proposal", async () => {
    const onReject = vi.fn();
    render(<CustomTopicReviewPanel topics={[topic]} onApprove={vi.fn()} onReject={onReject} />);
    fireEvent.click(screen.getByRole("button", { name: "Từ chối" }));
    fireEvent.click(screen.getByRole("button", { name: "Từ chối đề tài" }));
    expect(await screen.findByText("Cần nhập lý do từ chối")).toBeInTheDocument();
    expect(onReject).not.toHaveBeenCalled();
  });

  it("provides paging when more proposals exist", () => {
    const onPageChange = vi.fn();
    render(<CustomTopicReviewPanel topics={[topic]} page={0} total={11} onPageChange={onPageChange}
      onApprove={vi.fn()} onReject={vi.fn()} />);
    fireEvent.click(screen.getByTitle("2"));
    expect(onPageChange).toHaveBeenCalledWith(1);
  });

  it("surfaces review request failures", async () => {
    render(<CustomTopicReviewPanel topics={[topic]}
      onApprove={vi.fn().mockRejectedValue(new Error("request failed"))} onReject={vi.fn()} />);
    fireEvent.click(screen.getByRole("button", { name: "Duyệt" }));
    expect(await screen.findByText("Không thể xét duyệt đề tài tự đề xuất")).toBeInTheDocument();
  });

  it("marks a proposal opened from group oversight", () => {
    render(<CustomTopicReviewPanel topics={[topic]} focusTopicId="topic-1"
      onApprove={vi.fn()} onReject={vi.fn()} />);
    expect(screen.getByText("Được chọn từ trang nhóm")).toBeInTheDocument();
  });
});
