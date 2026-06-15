import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { describe, expect, it, vi } from "vitest";
import { ForcePasswordChangePage } from "./force-password-change-page";

vi.mock("../../../lib/firebase/auth", () => ({ changeCurrentPassword: vi.fn() }));
vi.mock("../../../lib/http/api-client", () => ({ apiClient: { post: vi.fn() } }));
vi.mock("../../../lib/query/query-client", () => ({
  queryClient: { invalidateQueries: vi.fn() }
}));

describe("ForcePasswordChangePage", () => {
  it("labels password update as required CMS onboarding UX", () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <ForcePasswordChangePage />
      </MemoryRouter>
    );
    expect(screen.getByText(/Hoàn tất thiết lập lần đầu/i)).toBeInTheDocument();
    expect(screen.getByText(/bước bảo mật bắt buộc/i)).toBeInTheDocument();
  });
});
