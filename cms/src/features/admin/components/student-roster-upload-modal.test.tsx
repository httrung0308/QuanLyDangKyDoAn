import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { StudentRosterUploadModal } from "./student-roster-upload-modal";

describe("StudentRosterUploadModal", () => {
  it("surfaces roster upload failures to the administrator", async () => {
    const onUpload = vi.fn().mockRejectedValue(new Error("Upload rejected"));
    render(
      <StudentRosterUploadModal
        open
        courses={[{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: false,
          lecturerCount: 0
        }]}
        onClose={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.mouseDown(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("CAP101 · Capstone"));
    const input = document.querySelector("input[type='file']") as HTMLInputElement;
    fireEvent.change(input, { target: { files: [new File(["x"], "roster.xlsx")] } });
    const uploadButton = screen.getByRole("button", { name: "Xác nhận thêm vào danh sách" });
    await waitFor(() => expect(uploadButton).toBeEnabled());
    fireEvent.click(uploadButton);

    await waitFor(() => expect(screen.getByText("Tải danh sách thất bại")).toBeInTheDocument());
  });

  it("explains that partial validation failures leave the existing roster unchanged", async () => {
    const onUpload = vi.fn().mockResolvedValue({ successCount: 0, failedCount: 1, failedRows: ["Row 3: MSSV is required"] });
    render(
      <StudentRosterUploadModal
        open
        courses={[{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: false,
          lecturerCount: 0
        }]}
        onClose={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.mouseDown(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("CAP101 · Capstone"));
    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "roster.xlsx")] }
    });
    const appendButton = screen.getByRole("button", { name: "Xác nhận thêm vào danh sách" });
    await waitFor(() => expect(appendButton).toBeEnabled());
    fireEvent.click(appendButton);

    expect(await screen.findByText("Chưa cập nhật danh sách vì có dòng không hợp lệ")).toBeInTheDocument();
  });

  it("defaults to append mode so existing students are retained", async () => {
    const onUpload = vi.fn().mockResolvedValue({ successCount: 1, failedCount: 0, failedRows: [] });
    render(
      <StudentRosterUploadModal
        open
        courses={[{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: false,
          lecturerCount: 0
        }]}
        onClose={vi.fn()}
        onUpload={onUpload}
      />
    );

    expect(screen.getByText("Thêm/cập nhật sinh viên, giữ nguyên danh sách hiện có")).toBeInTheDocument();
    expect(screen.getByText("Danh sách tải lên sẽ được thêm vào môn học")).toBeInTheDocument();

    fireEvent.mouseDown(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("CAP101 · Capstone"));
    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "roster.xlsx")] }
    });
    const appendButton = screen.getByRole("button", { name: "Xác nhận thêm vào danh sách" });
    await waitFor(() => expect(appendButton).toBeEnabled());
    fireEvent.click(appendButton);

    await waitFor(() => expect(onUpload).toHaveBeenCalledWith("course-1", expect.any(File), "append"));
  });

  it("requires explicit confirmation before replacing the roster", async () => {
    const onUpload = vi.fn().mockResolvedValue({ successCount: 1, failedCount: 0, failedRows: [] });
    render(
      <StudentRosterUploadModal
        open
        courses={[{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: false,
          lecturerCount: 0
        }]}
        onClose={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.mouseDown(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("CAP101 · Capstone"));
    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "roster.xlsx")] }
    });
    fireEvent.click(screen.getByLabelText("Thay thế toàn bộ danh sách hiện tại"));

    const replaceButton = screen.getByRole("button", { name: "Xác nhận thay thế" });
    expect(replaceButton).toBeDisabled();

    fireEvent.click(screen.getByRole("checkbox"));
    await waitFor(() => expect(replaceButton).toBeEnabled());
    fireEvent.click(replaceButton);

    await waitFor(() => expect(onUpload).toHaveBeenCalledWith("course-1", expect.any(File), "replace"));
  });

  it("previews parsed rows and imports administrator edits", async () => {
    const onPreview = vi.fn().mockResolvedValue({
      rows: [{ mssv: "SV001", fullName: "Nguyen Van A", className: "D20_TH01" }],
      failedRows: ["Dòng 3: MSSV trống"]
    });
    const onImportRows = vi.fn().mockResolvedValue({ successCount: 1, failedCount: 0, failedRows: [] });
    render(
      <StudentRosterUploadModal
        open
        courses={[{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: false,
          lecturerCount: 0
        }]}
        onClose={vi.fn()}
        onPreview={onPreview}
        onImportRows={onImportRows}
        onUpload={vi.fn()}
      />
    );

    fireEvent.mouseDown(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("CAP101 · Capstone"));
    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "roster.xlsx")] }
    });

    expect(await screen.findByText("Có dòng cần kiểm tra")).toBeInTheDocument();
    const fullNameInput = await screen.findByDisplayValue("Nguyen Van A");
    fireEvent.change(fullNameInput, { target: { value: "Nguyen Van B" } });
    fireEvent.click(screen.getByRole("button", { name: "Xác nhận thêm vào danh sách" }));

    await waitFor(() => expect(onImportRows).toHaveBeenCalledWith(
      "course-1",
      [{ mssv: "SV001", fullName: "Nguyen Van B", className: "D20_TH01" }],
      "append"
    ));
  });

  it("does not fall back to direct upload when preview endpoint is missing", async () => {
    const onPreview = vi.fn().mockRejectedValue({ response: { status: 404 } });
    const onUpload = vi.fn();
    render(
      <StudentRosterUploadModal
        open
        courses={[{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: false,
          lecturerCount: 0
        }]}
        onClose={vi.fn()}
        onPreview={onPreview}
        onImportRows={vi.fn()}
        onUpload={onUpload}
      />
    );

    fireEvent.mouseDown(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("CAP101 · Capstone"));
    fireEvent.change(document.querySelector("input[type='file']") as HTMLInputElement, {
      target: { files: [new File(["x"], "roster.xlsx")] }
    });

    expect(await screen.findByText("Tải danh sách thất bại")).toBeInTheDocument();
    expect(screen.getByText(/Backend đang chạy chưa có endpoint/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Xác nhận thêm vào danh sách" })).toBeDisabled();
    expect(onUpload).not.toHaveBeenCalled();
  });
});
