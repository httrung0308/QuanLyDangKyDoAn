import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import type { PropsWithChildren, ReactElement } from "react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { setUserActive, type AdminUser, type PageResponse } from "./admin-api";
import { adminKeys, useSetUserActiveMutation } from "./use-admin-queries";

vi.mock("./admin-api", () => ({
  createCourse: vi.fn(),
  fetchAdminUsers: vi.fn(),
  fetchCourse: vi.fn(),
  fetchCourses: vi.fn(),
  fetchDashboardStats: vi.fn(),
  setUserActive: vi.fn(),
  updateCourse: vi.fn(),
  uploadStudentRoster: vi.fn()
}));

const activeStudent: PageResponse<AdminUser> = {
  items: [{ id: "student-1", email: "student@test.com", role: "STUDENT", isActive: true }],
  page: 0,
  size: 20,
  totalElements: 1,
  totalPages: 1,
  hasNext: false,
  hasPrevious: false
};

describe("useSetUserActiveMutation", () => {
  let client: QueryClient;
  let wrapper: ({ children }: PropsWithChildren) => ReactElement;

  beforeEach(() => {
    client = new QueryClient({ defaultOptions: { mutations: { retry: false }, queries: { retry: false } } });
    client.setQueryData(adminKeys.students, activeStudent);
    wrapper = ({ children }) => <QueryClientProvider client={client}>{children}</QueryClientProvider>;
    vi.clearAllMocks();
  });

  it("updates account status immediately while the request is in flight", async () => {
    let resolve!: () => void;
    vi.mocked(setUserActive).mockImplementation(() => new Promise<void>((done) => { resolve = done; }));
    const { result } = renderHook(() => useSetUserActiveMutation(), { wrapper });

    act(() => result.current.mutate({ uid: "student-1", active: false }));
    await waitFor(() => expect(client.getQueryData<PageResponse<AdminUser>>(adminKeys.students)?.items[0].isActive).toBe(false));
    resolve();
  });

  it("restores status when the request fails", async () => {
    vi.mocked(setUserActive).mockRejectedValue(new Error("denied"));
    const { result } = renderHook(() => useSetUserActiveMutation(), { wrapper });

    act(() => result.current.mutate({ uid: "student-1", active: false }));
    await waitFor(() => expect(result.current.isError).toBe(true));
    expect(client.getQueryData<PageResponse<AdminUser>>(adminKeys.students)?.items[0].isActive).toBe(true);
  });
});
