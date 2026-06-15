import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import type { PropsWithChildren } from "react";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { FirebaseConfigurationError, loginWithEmail } from "../../../lib/firebase/auth";
import { LoginPage } from "./login-page";

function LoginTestRouter({ children }: PropsWithChildren) {
  return <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>{children}</MemoryRouter>;
}

vi.mock("../../../lib/firebase/auth", () => ({
  FirebaseConfigurationError: class FirebaseConfigurationError extends Error {
    constructor(message = "Firebase is not configured.") {
      super(message);
    }
  },
  loginWithEmail: vi.fn()
}));

vi.mock("react-router-dom", async () => {
  const actual = await vi.importActual<typeof import("react-router-dom")>("react-router-dom");
  return { ...actual, useNavigate: () => vi.fn() };
});

describe("LoginPage", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("shows missing Firebase configuration separately from invalid credentials", async () => {
    vi.mocked(loginWithEmail).mockRejectedValue(new FirebaseConfigurationError());

    render(<LoginPage />, { wrapper: LoginTestRouter });
    fireEvent.change(screen.getByLabelText("Email"), { target: { value: "admin@test.local" } });
    fireEvent.change(screen.getByLabelText("Mật khẩu"), { target: { value: "password" } });
    fireEvent.click(screen.getByRole("button", { name: "Đăng nhập" }));

    await waitFor(() => {
      expect(screen.getByText(/Firebase is not configured/)).toBeInTheDocument();
    });
  });

  it("shows invalid credentials in Vietnamese", async () => {
    vi.mocked(loginWithEmail).mockRejectedValue(new Error("invalid credentials"));

    render(<LoginPage />, { wrapper: LoginTestRouter });
    fireEvent.change(screen.getByLabelText("Email"), { target: { value: "admin@test.local" } });
    fireEvent.change(screen.getByLabelText("Mật khẩu"), { target: { value: "wrong-password" } });
    fireEvent.click(screen.getByRole("button", { name: "Đăng nhập" }));

    await waitFor(() => {
      expect(screen.getByText("Email hoặc mật khẩu không chính xác.")).toBeInTheDocument();
    });
  });

  it("keeps the CMS staff login copy while using the imported login surface", () => {
    render(<LoginPage />, { wrapper: LoginTestRouter });

    expect(screen.getByRole("heading", { name: "Đăng nhập CMS" })).toBeInTheDocument();
    expect(screen.getByText("Dành cho quản trị viên và giảng viên.")).toBeInTheDocument();
    expect(screen.queryByText("Nếu chưa có tài khoản, hãy liên hệ quản trị viên hệ thống.")).not.toBeInTheDocument();
  });
});
