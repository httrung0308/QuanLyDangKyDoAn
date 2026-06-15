import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { describe, expect, it } from "vitest";
import { AuthShell } from "./auth-shell";

describe("AuthShell", () => {
  it("uses the imported login-page visual structure without changing routed content", () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <Routes>
          <Route element={<AuthShell />}>
            <Route index element={<button>Đăng nhập</button>} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByTestId("source-login-background")).toBeInTheDocument();
    expect(screen.getByTestId("source-login-card")).toBeInTheDocument();
    expect(screen.getByText("Cổng CMS HUIT")).toBeInTheDocument();
    expect(
      screen.getByText(
        "Quản lý môn học, đề tài, nhóm sinh viên cho Giảng viên; Quản lý tài khoản, chương trình dạy cho Quản trị viên"
      )
    ).toBeInTheDocument();
    expect(screen.queryByText("Cổng quản lý học vụ")).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Đăng nhập" })).toBeInTheDocument();
  });
});
