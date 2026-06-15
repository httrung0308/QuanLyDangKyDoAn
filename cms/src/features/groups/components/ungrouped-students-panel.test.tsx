import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { UngroupedStudentsPanel } from "./ungrouped-students-panel";

describe("UngroupedStudentsPanel", () => {
  it("renders server-projected ungrouped roster entries", () => {
    render(<UngroupedStudentsPanel students={[{
      userId: "student-1", mssv: "SV001", displayName: "Lan Tran", active: true
    }]} loading={false} page={0} total={1} onPageChange={vi.fn()} />);

    expect(screen.getByText("SV001 - Lan Tran")).toBeInTheDocument();
    expect(screen.getByText("Sinh viên chưa có nhóm (1)")).toBeInTheDocument();
  });
});
