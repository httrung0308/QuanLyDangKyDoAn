import { fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { describe, expect, it, vi } from "vitest";
import { StaffShell } from "./staff-shell";

vi.mock("../../lib/firebase/auth", () => ({ logout: vi.fn() }));

describe("StaffShell", () => {
  it("renders the HUIT brand and Vietnamese staff workspace", () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <Routes>
          <Route element={<StaffShell role="admin" />}>
            <Route index element={<div>Workspace content</div>} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByAltText("HUIT CMS")).toBeInTheDocument();
    expect(screen.getByTestId("staff-shell")).toHaveClass("staff-shell");
    expect(screen.queryByText("Cổng cán bộ")).not.toBeInTheDocument();
    expect(screen.getByText("Không gian quản trị")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Bỏ qua điều hướng" })).toHaveAttribute("href", "#workspace-main");
    expect(screen.getByText("Workspace content")).toBeInTheDocument();
  });

  it("switches to the compact HUIT logo when the desktop sidebar is collapsed", () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <Routes>
          <Route element={<StaffShell role="admin" />}>
            <Route index element={<div>Workspace content</div>} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByAltText("HUIT CMS")).toHaveAttribute("src", "/assets/images/long_logo.png");
    fireEvent.click(screen.getByRole("button", { name: "Thu gọn thanh điều hướng" }));

    expect(screen.getByAltText("HUIT CMS")).toHaveAttribute("src", "/assets/images/huit-logo.png");
  });

  it("opens and closes the mobile navigation without altering staff routes", () => {
    render(
      <MemoryRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <Routes>
          <Route element={<StaffShell role="admin" />}>
            <Route index element={<div>Workspace content</div>} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    fireEvent.click(screen.getByRole("button", { name: "Mở menu điều hướng" }));
    expect(screen.getByRole("navigation", { name: "Điều hướng CMS trên di động" })).toBeInTheDocument();
    expect(screen.getAllByRole("link", { name: /Môn học/ })[0]).toHaveAttribute("href", "/admin/courses");

    fireEvent.click(screen.getByRole("button", { name: "Đóng menu điều hướng" }));
    expect(screen.queryByRole("navigation", { name: "Điều hướng CMS trên di động" })).not.toBeInTheDocument();
  });

  it("marks only the current sidebar route as active", () => {
    render(
      <MemoryRouter initialEntries={["/admin/courses"]} future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>
        <Routes>
          <Route element={<StaffShell role="admin" />}>
            <Route path="/admin/courses" element={<div>Courses content</div>} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByRole("link", { name: /Tổng quan/ })).not.toHaveClass("active");
    expect(screen.getByRole("link", { name: /Môn học/ })).toHaveClass("active");
  });
});
