import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { WorkflowDistributionChart } from "./workflow-distribution-chart";

vi.mock("echarts/core", () => ({
  init: () => ({ setOption: vi.fn(), resize: vi.fn(), dispose: vi.fn() }),
  use: vi.fn()
}));
vi.mock("echarts/charts", () => ({ BarChart: {}, LineChart: {} }));
vi.mock("echarts/components", () => ({ GridComponent: {}, TooltipComponent: {} }));
vi.mock("echarts/renderers", () => ({ CanvasRenderer: {} }));

describe("WorkflowDistributionChart", () => {
  it("provides an accessible data equivalent for the canvas visualization", () => {
    render(<WorkflowDistributionChart data={[{ key: "approved", count: 6 }, { key: "pending", count: 2 }]} />);

    expect(screen.getByText("Đã duyệt")).toBeInTheDocument();
    expect(screen.getByText("6")).toBeInTheDocument();
    expect(screen.getByText("Chờ duyệt")).toBeInTheDocument();
  });

  it("renders a meaningful empty state without a blank chart", () => {
    render(<WorkflowDistributionChart data={[]} />);

    expect(screen.getByText("Chưa có dữ liệu trạng thái đề tài trong kỳ này")).toBeInTheDocument();
    expect(screen.queryByRole("img")).not.toBeInTheDocument();
  });
});
