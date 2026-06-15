import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import type { PropsWithChildren, ReactElement } from "react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { apiClient } from "../../../lib/http/api-client";
import { useTopicTemplateDownloadMutation } from "./use-topic-queries";

vi.mock("../../../lib/http/api-client", () => ({
  apiClient: { get: vi.fn(), post: vi.fn(), patch: vi.fn(), delete: vi.fn() }
}));

describe("useTopicTemplateDownloadMutation", () => {
  let wrapper: ({ children }: PropsWithChildren) => ReactElement;
  let click: ReturnType<typeof vi.fn>;
  let anchor: HTMLAnchorElement;

  beforeEach(() => {
    wrapper = ({ children }) => (
      <QueryClientProvider client={new QueryClient({ defaultOptions: { mutations: { retry: false } } })}>
        {children}
      </QueryClientProvider>
    );
    click = vi.fn();
    Object.defineProperty(URL, "createObjectURL", {
      configurable: true,
      value: vi.fn(() => "blob:topic-template")
    });
    Object.defineProperty(URL, "revokeObjectURL", {
      configurable: true,
      value: vi.fn()
    });
    anchor = document.createElement("a");
    anchor.click = click;
    vi.clearAllMocks();
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  it("creates the template in the browser without calling the backend", async () => {
    const { result } = renderHook(() => useTopicTemplateDownloadMutation("course-1"), { wrapper });
    vi.spyOn(document, "createElement").mockReturnValue(anchor);

    await act(async () => {
      await result.current.mutateAsync();
    });

    await waitFor(() => expect(click).toHaveBeenCalled());
    expect(apiClient.get).not.toHaveBeenCalled();
    expect(anchor.download).toBe("mau-upload-de-tai-course-1.xlsx");
  });
});
