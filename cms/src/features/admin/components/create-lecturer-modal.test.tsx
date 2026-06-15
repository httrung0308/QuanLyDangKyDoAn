import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { CreateLecturerModal } from "./create-lecturer-modal";

describe("CreateLecturerModal", () => {
  it("masks and clears the one-time password when closed", async () => {
    const onCreate = vi.fn().mockResolvedValue({
      uid: "lecturer-1",
      email: "lecturer@test.com",
      tempPassword: "TempSecret123!"
    });

    const { rerender } = render(
      <CreateLecturerModal open onClose={vi.fn()} onCreate={onCreate} />
    );

    fireEvent.change(screen.getByLabelText("Email"), { target: { value: "lecturer@test.com" } });
    fireEvent.change(screen.getByLabelText("Họ tên"), { target: { value: "Lecturer One" } });
    fireEvent.change(screen.getByLabelText("Khoa"), { target: { value: "Computer Science" } });
    fireEvent.click(screen.getByRole("button", { name: "Tạo giảng viên" }));

    await screen.findByText("Đã tạo mật khẩu tạm");
    expect(screen.queryByText("TempSecret123!")).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Hiện mật khẩu" }));
    expect(screen.getByText("TempSecret123!")).toBeInTheDocument();

    rerender(<CreateLecturerModal open={false} onClose={vi.fn()} onCreate={onCreate} />);
    rerender(<CreateLecturerModal open onClose={vi.fn()} onCreate={onCreate} />);

    await waitFor(() => expect(screen.queryByText("Đã tạo mật khẩu tạm")).not.toBeInTheDocument());
    expect(screen.queryByText("TempSecret123!")).not.toBeInTheDocument();
  });

  it("shows provisioning failures without disclosing a secret", async () => {
    const onCreate = vi.fn().mockRejectedValue(new Error("conflict"));
    render(<CreateLecturerModal open onClose={vi.fn()} onCreate={onCreate} />);

    fireEvent.change(screen.getByLabelText("Email"), { target: { value: "lecturer@test.com" } });
    fireEvent.change(screen.getByLabelText("Họ tên"), { target: { value: "Lecturer One" } });
    fireEvent.change(screen.getByLabelText("Khoa"), { target: { value: "Computer Science" } });
    fireEvent.click(screen.getByRole("button", { name: "Tạo giảng viên" }));

    expect(await screen.findByText("Tạo giảng viên thất bại")).toBeInTheDocument();
    expect(screen.queryByText("Đã tạo mật khẩu tạm")).not.toBeInTheDocument();
  });
});
