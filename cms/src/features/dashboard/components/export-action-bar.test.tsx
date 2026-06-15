import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ExportActionBar } from "./export-action-bar";

describe("ExportActionBar", () => {
  it("exports only a course present in the currently visible filtered slice", () => {
    const onExport = vi.fn();
    render(<ExportActionBar
      courses={[{ courseId: "course-1", courseCode: "CAP101", courseName: "Capstone", semester: "Spring", academicYear: "2025-2026", totalTopics: 2, pendingCustomTopics: 0, formingGroups: 0, registeredGroups: 1 }]}
      selectedCourseId="course-1"
      filterLabel="Spring / 2025-2026"
      exporting={false}
      onCourseChange={vi.fn()}
      onExport={onExport}
    />);

    expect(screen.getByText("Chọn khóa học trong phạm vi: Spring / 2025-2026")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Xuất Nhóm" }));
    expect(onExport).toHaveBeenCalledWith("course-1", "groups");
  });
});
