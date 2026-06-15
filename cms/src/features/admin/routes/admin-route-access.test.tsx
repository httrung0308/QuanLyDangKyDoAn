import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { RoleGuard } from "../../../app/router/role-guard";
import { useCurrentUserQuery } from "../../auth/api/use-current-user-query";
import { useAuthSession } from "../../auth/context/auth-session-context";

vi.mock("../../auth/context/auth-session-context", () => ({ useAuthSession: vi.fn() }));
vi.mock("../../auth/api/use-current-user-query", () => ({ useCurrentUserQuery: vi.fn() }));

const mockSession = vi.mocked(useAuthSession);
const mockProfile = vi.mocked(useCurrentUserQuery);

function renderAdminGate(role: "admin" | "lecturer") {
  mockSession.mockReturnValue({ firebaseUser: { uid: "staff" }, loading: false } as never);
  mockProfile.mockReturnValue({ data: { role, mustChangePassword: false }, isLoading: false } as never);

  render(
    <MemoryRouter
      initialEntries={["/admin/courses"]}
      future={{ v7_relativeSplatPath: true, v7_startTransition: true }}
    >
      <Routes>
        <Route element={<RoleGuard allowedRoles={["admin"]} />}>
          <Route path="/admin/courses" element={<div>Admin courses</div>} />
        </Route>
        <Route path="/forbidden" element={<div>Forbidden</div>} />
      </Routes>
    </MemoryRouter>
  );
}

describe("admin route access", () => {
  beforeEach(() => vi.clearAllMocks());

  it("blocks lecturers from admin routes", () => {
    renderAdminGate("lecturer");
    expect(screen.getByText("Forbidden")).toBeInTheDocument();
  });

  it("allows admins into admin routes", () => {
    renderAdminGate("admin");
    expect(screen.getByText("Admin courses")).toBeInTheDocument();
  });
});
