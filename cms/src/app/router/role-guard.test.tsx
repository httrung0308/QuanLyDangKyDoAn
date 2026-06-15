import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { RoleGuard } from "./role-guard";
import { useAuthSession } from "../../features/auth/context/auth-session-context";
import { useCurrentUserQuery } from "../../features/auth/api/use-current-user-query";

vi.mock("../../features/auth/context/auth-session-context", () => ({ useAuthSession: vi.fn() }));
vi.mock("../../features/auth/api/use-current-user-query", () => ({ useCurrentUserQuery: vi.fn() }));

const mockSession = vi.mocked(useAuthSession);
const mockProfile = vi.mocked(useCurrentUserQuery);

function renderGuard(roles: Array<"admin" | "lecturer">) {
  return render(
    <MemoryRouter
      initialEntries={["/admin"]}
      future={{ v7_relativeSplatPath: true, v7_startTransition: true }}
    >
      <Routes>
        <Route element={<RoleGuard allowedRoles={roles} />}>
          <Route path="/admin" element={<div>Allowed workspace</div>} />
        </Route>
        <Route path="/login" element={<div>Login destination</div>} />
        <Route path="/change-password" element={<div>Password destination</div>} />
        <Route path="/forbidden" element={<div>Forbidden destination</div>} />
      </Routes>
    </MemoryRouter>
  );
}

describe("RoleGuard", () => {
  beforeEach(() => {
    mockSession.mockReturnValue({ firebaseUser: { uid: "staff" }, loading: false } as never);
  });

  it("renders a matching staff role returned by the backend profile", () => {
    mockProfile.mockReturnValue({ data: { role: "admin", mustChangePassword: false }, isLoading: false } as never);
    renderGuard(["admin"]);
    expect(screen.getByText("Allowed workspace")).toBeInTheDocument();
  });

  it("redirects a user required to change password before entering the shell", () => {
    mockProfile.mockReturnValue({ data: { role: "lecturer", mustChangePassword: true }, isLoading: false } as never);
    renderGuard(["lecturer"]);
    expect(screen.getByText("Password destination")).toBeInTheDocument();
  });

  it("redirects staff without the requested backend role", () => {
    mockProfile.mockReturnValue({ data: { role: "lecturer", mustChangePassword: false }, isLoading: false } as never);
    renderGuard(["admin"]);
    expect(screen.getByText("Forbidden destination")).toBeInTheDocument();
  });
});
