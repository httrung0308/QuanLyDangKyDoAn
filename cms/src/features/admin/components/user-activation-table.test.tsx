import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { UserActivationTable } from "./user-activation-table";

describe("UserActivationTable", () => {
  it("requires confirmation before disabling an account", async () => {
    const onSetActive = vi.fn();
    render(
      <UserActivationTable
        users={[{ id: "lecturer-1", email: "staff@test.com", role: "LECTURER", isActive: true }]}
        onSetActive={onSetActive}
      />
    );

    fireEvent.click(screen.getByRole("button", { name: "Khóa" }));
    expect(onSetActive).not.toHaveBeenCalled();
    fireEvent.click(await screen.findByRole("button", { name: "Xác nhận" }));
    expect(onSetActive).toHaveBeenCalledWith("lecturer-1", false);
  });

  it("locks account actions while an update is pending", () => {
    render(
      <UserActivationTable
        users={[{ id: "lecturer-1", email: "staff@test.com", role: "LECTURER", isActive: true }]}
        pendingUid="lecturer-1"
        onSetActive={vi.fn()}
      />
    );

    expect(screen.getByRole("button", { name: /Khóa/ })).toBeDisabled();
  });
});
