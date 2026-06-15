import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { TopicFormDrawer } from "./topic-form-drawer";

describe("TopicFormDrawer", () => {
  it("validates lecturer topic fields before saving", async () => {
    const onSave = vi.fn();
    render(<TopicFormDrawer open onClose={vi.fn()} onSave={onSave} />);

    fireEvent.click(screen.getByRole("button", { name: "Lưu đề tài" }));
    expect(await screen.findByText("Tên đề tài là bắt buộc")).toBeInTheDocument();
    expect(onSave).not.toHaveBeenCalled();

    fireEvent.change(screen.getByLabelText("Tên đề tài"), { target: { value: "Power forecasting" } });
    fireEvent.click(screen.getByRole("button", { name: "Lưu đề tài" }));
    await waitFor(() => expect(onSave).toHaveBeenCalledWith(expect.objectContaining({
      title: "Power forecasting",
      difficulty: "medium",
      maxGroups: 1
    })));
  });
});
