import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { TopicExcelUploadModal } from "./topic-excel-upload-modal";

describe("TopicExcelUploadModal", () => {
  it("shows template structure and downloads the sample file", async () => {
    const onDownloadTemplate = vi.fn().mockResolvedValue(undefined);
    render(
      <TopicExcelUploadModal
        open
        onCancel={vi.fn()}
        onDownloadTemplate={onDownloadTemplate}
        onUpload={vi.fn()}
      />
    );

    expect(screen.getAllByText("Tên đề tài").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Độ khó").length).toBeGreaterThan(0);
    fireEvent.click(screen.getByRole("button", { name: "Tải file mẫu" }));

    await waitFor(() => expect(onDownloadTemplate).toHaveBeenCalled());
  });

  it("uploads the selected Excel file and shows import result", async () => {
    const onUpload = vi.fn().mockResolvedValue({ successCount: 2, failedCount: 0, failedRows: [] });
    render(
      <TopicExcelUploadModal
        open
        onCancel={vi.fn()}
        onDownloadTemplate={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "topics.xlsx")] }
    });
    const uploadButton = screen.getByRole("button", { name: "Xác nhận tạo đề tài" });
    await waitFor(() => expect(uploadButton).toBeEnabled());
    fireEvent.click(uploadButton);

    await waitFor(() => expect(onUpload).toHaveBeenCalledWith(expect.any(File)));
    expect(await screen.findByText("Đã tạo 2 đề tài")).toBeInTheDocument();
  });

  it("keeps modal open and reports invalid rows", async () => {
    const onUpload = vi.fn().mockResolvedValue({
      successCount: 0,
      failedCount: 1,
      failedRows: ["Dòng 2: Tên đề tài là bắt buộc"]
    });
    render(
      <TopicExcelUploadModal
        open
        onCancel={vi.fn()}
        onDownloadTemplate={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "topics.xlsx")] }
    });
    const uploadButton = screen.getByRole("button", { name: "Xác nhận tạo đề tài" });
    await waitFor(() => expect(uploadButton).toBeEnabled());
    fireEvent.click(uploadButton);

    expect(await screen.findByText("Chưa tạo đề tài vì file có dòng không hợp lệ")).toBeInTheDocument();
    expect(screen.getByText("Dòng 2: Tên đề tài là bắt buộc")).toBeInTheDocument();
  });

  it("previews parsed topics and imports lecturer edits", async () => {
    const onPreview = vi.fn().mockResolvedValue({
      rows: [{
        title: "Topic A",
        description: "Old description",
        technologies: "React",
        difficulty: "medium",
        maxGroups: 2
      }],
      failedRows: ["Dòng 4: Số nhóm phải lớn hơn 0"]
    });
    const onImportRows = vi.fn().mockResolvedValue({ successCount: 1, failedCount: 0, failedRows: [] });
    render(
      <TopicExcelUploadModal
        open
        onCancel={vi.fn()}
        onDownloadTemplate={vi.fn()}
        onPreview={onPreview}
        onImportRows={onImportRows}
        onUpload={vi.fn()}
      />
    );

    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "topics.xlsx")] }
    });

    expect(await screen.findByText("Có dòng cần kiểm tra")).toBeInTheDocument();
    fireEvent.change(await screen.findByDisplayValue("Topic A"), { target: { value: "Topic B" } });
    fireEvent.click(screen.getByRole("button", { name: "Xác nhận tạo đề tài" }));

    await waitFor(() => expect(onImportRows).toHaveBeenCalledWith([{
      title: "Topic B",
      description: "Old description",
      technologies: "React",
      difficulty: "medium",
      maxGroups: 2
    }]));
  });

  it("does not fall back to direct upload when preview endpoint is missing", async () => {
    const onPreview = vi.fn().mockRejectedValue({ response: { status: 404 } });
    const onUpload = vi.fn();
    render(
      <TopicExcelUploadModal
        open
        onCancel={vi.fn()}
        onDownloadTemplate={vi.fn()}
        onPreview={onPreview}
        onImportRows={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "topics.xlsx")] }
    });

    expect(await screen.findByText("Upload thất bại")).toBeInTheDocument();
    expect(screen.getByText(/Backend đang chạy chưa có endpoint/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Xác nhận tạo đề tài" })).toBeDisabled();
    expect(onUpload).not.toHaveBeenCalled();
  });
});
