import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { TopicDeleteModal } from "./topic-delete-modal";

describe("TopicDeleteModal", () => {
  it("requires a cancellation reason before any destructive topic removal", async () => {
    const onDelete = vi.fn();
    render(<TopicDeleteModal open topicTitle="Grid audit" onCancel={vi.fn()} onDelete={onDelete} />);

    fireEvent.click(screen.getByRole("button", { name: "Xóa đề tài" }));
    expect(await screen.findByText("Cần nhập lý do hủy")).toBeInTheDocument();
    expect(onDelete).not.toHaveBeenCalled();
  });
});
