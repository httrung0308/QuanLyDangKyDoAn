import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { GroupAuditDrawer } from "./group-audit-drawer";

describe("GroupAuditDrawer", () => {
  it("shows member and topic registration history without student documents", () => {
    render(<GroupAuditDrawer open loading={false} onClose={vi.fn()} group={{
      id: "group-1", name: "Alpha", status: "registered", leaderDisplayName: "Lan",
      members: [{ userId: "student-1", displayName: "Lan", mssv: "SV001", role: "leader" }],
      registrationHistory: [{ id: "r1", topicId: "topic-1", topicTitle: "Grid", status: "approved" }]
    }} />);

    expect(screen.getByText("SV001 - Lan")).toBeInTheDocument();
    expect(screen.getByText("Grid")).toBeInTheDocument();
    expect(screen.queryByText(/tài liệu/i)).not.toBeInTheDocument();
  });
});
