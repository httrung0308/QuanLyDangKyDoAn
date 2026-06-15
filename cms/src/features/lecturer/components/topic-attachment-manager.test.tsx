import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { TopicAttachmentManager } from "./topic-attachment-manager";

describe("TopicAttachmentManager", () => {
  it("labels supporting attachments without exposing group document actions", () => {
    render(<TopicAttachmentManager topicId="topic-1" attachments={[]} onUpload={vi.fn()} onDelete={vi.fn()} />);

    expect(screen.getByRole("heading", { name: "Tệp đính kèm" })).toBeInTheDocument();
    expect(screen.queryByText(/tài liệu nhóm/i)).not.toBeInTheDocument();
  });

  it("surfaces metadata write failures", async () => {
    render(<TopicAttachmentManager topicId="topic-1" attachments={[]}
      onUpload={vi.fn().mockRejectedValue(new Error("write failed"))} onDelete={vi.fn()} />);
    const file = new File(["brief"], "brief.pdf", { type: "application/pdf" });
    fireEvent.change(screen.getByLabelText("Tệp đính kèm"), { target: { files: [file] } });
    fireEvent.click(screen.getByRole("button", { name: /Tải tệp lên/ }));
    expect(await screen.findByText("Không thể cập nhật tệp đính kèm")).toBeInTheDocument();
  });

  it("surfaces metadata delete failures", async () => {
    render(<TopicAttachmentManager topicId="topic-1" attachments={[{
      id: "attachment-1", topicId: "topic-1", fileName: "brief.pdf", downloadUrl: "https://storage.googleapis.com/b/file",
      storagePath: "topics/topic-1/attachments/brief.pdf", fileType: "pdf", sizeBytes: 512
    }]} onUpload={vi.fn()} onDelete={vi.fn().mockRejectedValue(new Error("delete failed"))} />);
    fireEvent.click(screen.getByRole("button", { name: "Xóa brief.pdf" }));
    expect(await screen.findByText("Không thể cập nhật tệp đính kèm")).toBeInTheDocument();
  });
});
