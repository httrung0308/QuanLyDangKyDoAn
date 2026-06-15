import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { CourseEditorDrawer } from "./course-editor-drawer";

describe("CourseEditorDrawer", () => {
  it("blocks save until required course fields are filled", async () => {
    const onSave = vi.fn();
    render(
      <CourseEditorDrawer
        open
        lecturers={[]}
        onClose={vi.fn()}
        onSave={onSave}
      />
    );

    fireEvent.click(screen.getByRole("button", { name: "Lưu môn học" }));
    expect(await screen.findByText("Tên môn học là bắt buộc")).toBeInTheDocument();
    expect(onSave).not.toHaveBeenCalled();

    expect(screen.getByRole("button", { name: "Lưu môn học" })).toBeEnabled();
    const codeInput = screen.getByLabelText("Mã môn học");
    const nameInput = screen.getByLabelText("Tên môn học");
    expect(codeInput).toBeInTheDocument();
    expect(nameInput).toBeInTheDocument();
    expect(codeInput.compareDocumentPosition(nameInput) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(screen.getByLabelText("Học kỳ")).toBeInTheDocument();
    expect(screen.getByLabelText("Năm học")).toBeInTheDocument();
    expect(screen.getByRole("switch", { name: "Cho phép sinh viên tự đề xuất đề tài" })).toBeChecked();
  });

  it("does not overwrite lecturer assignment or roster fields during unrelated edit", async () => {
    const onSave = vi.fn();
    render(
      <CourseEditorDrawer
        open
        course={{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "Spring",
          academicYear: "2025-2026",
          faculty: "Computer Science",
          status: "active",
          allowCustomTopic: true,
          lecturerCount: 1,
          lecturerIds: ["lecturer-1"],
          minGroupSize: 2,
          maxGroupSize: 5
        } as never}
        lecturers={[{
          id: "lecturer-1",
          email: "lecturer@test.com",
          role: "LECTURER",
          isActive: true
        }]}
        onClose={vi.fn()}
        onSave={onSave}
      />
    );

    fireEvent.click(screen.getByRole("button", { name: "Lưu môn học" }));

    await waitFor(() => expect(onSave).toHaveBeenCalled());
    expect(onSave.mock.calls[0][0].lecturerIds).toBeUndefined();
    expect(onSave.mock.calls[0][0]).not.toHaveProperty("enrolledMssv");
    expect(onSave.mock.calls[0][0]).not.toHaveProperty("enrolledClasses");
  });

  it("blocks assignment input when lecturer options fail to load", () => {
    render(
      <CourseEditorDrawer
        open
        lecturers={[]}
        lecturersUnavailable
        onClose={vi.fn()}
        onSave={vi.fn()}
      />
    );

    expect(screen.getByText("Không thể tải danh sách giảng viên")).toBeInTheDocument();
    expect(screen.getByLabelText("Giảng viên phụ trách").closest(".ant-select")).toHaveClass("ant-select-disabled");
  });

  it("filters lecturers by selected faculty and forwards live search text", () => {
    const onLecturerSearch = vi.fn();
    render(
      <CourseEditorDrawer
        open
        course={{
          id: "course-1",
          name: "Capstone",
          code: "CAP101",
          semester: "HK1",
          academicYear: "2026-2027",
          faculty: "Khoa Công nghệ Thông tin",
          status: "active",
          allowCustomTopic: true,
          lecturerCount: 0,
          lecturerIds: [],
          minGroupSize: 2,
          maxGroupSize: 5
        } as never}
        lecturers={[
          {
            id: "lecturer-1",
            email: "fit@test.com",
            displayName: "Nguyen FIT",
            role: "LECTURER",
            faculty: "Khoa Công nghệ Thông tin",
            isActive: true
          },
          {
            id: "lecturer-2",
            email: "law@test.com",
            displayName: "Nguyen Law",
            role: "LECTURER",
            faculty: "Khoa Luật",
            isActive: true
          }
        ]}
        onClose={vi.fn()}
        onLecturerSearch={onLecturerSearch}
        onSave={vi.fn()}
      />
    );

    fireEvent.mouseDown(screen.getByLabelText("Giảng viên phụ trách"));

    expect(screen.getByText("Nguyen FIT")).toBeInTheDocument();
    expect(screen.queryByText("Nguyen Law")).not.toBeInTheDocument();

    fireEvent.change(screen.getByRole("combobox", { name: "Giảng viên phụ trách" }), { target: { value: "Ngu" } });
    expect(onLecturerSearch).toHaveBeenCalledWith("Ngu");
  });
});
