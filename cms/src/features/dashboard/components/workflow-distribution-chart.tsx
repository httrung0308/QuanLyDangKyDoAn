import { BarChart } from "echarts/charts";
import { GridComponent, TooltipComponent } from "echarts/components";
import * as echarts from "echarts/core";
import { CanvasRenderer } from "echarts/renderers";
import { Card, Empty, Table } from "antd";
import { useEffect, useMemo, useRef } from "react";
import type { DistributionItem } from "../api/dashboard-api";

echarts.use([BarChart, GridComponent, TooltipComponent, CanvasRenderer]);

interface Props {
  data?: DistributionItem[];
  loading?: boolean;
}

const statusLabels: Record<string, string> = {
  approved: "Đã duyệt",
  pending: "Chờ duyệt",
  rejected: "Từ chối",
  cancelled: "Đã hủy",
  forming: "Đang lập nhóm",
  registered: "Đã đăng ký"
};

export function WorkflowDistributionChart({ data = [], loading = false }: Props) {
  const container = useRef<HTMLDivElement>(null);
  const labels = useMemo(() => data.map((item) => statusLabels[item.key] ?? item.key), [data]);

  useEffect(() => {
    if (!container.current) return undefined;
    const chart = echarts.init(container.current);
    chart.setOption({
      tooltip: { trigger: "axis", backgroundColor: "#FFFFFF", borderColor: "#E4E7EC", textStyle: { color: "#344054" } },
      grid: { left: 44, right: 18, top: 28, bottom: 44 },
      xAxis: {
        type: "category",
        data: labels,
        axisLabel: { color: "#667085", interval: 0 },
        axisLine: { lineStyle: { color: "#EAECF0" } }
      },
      yAxis: {
        type: "value",
        minInterval: 1,
        axisLabel: { color: "#667085" },
        splitLine: { lineStyle: { color: "#EAECF0" } }
      },
      series: [{
        data: data.map((item) => item.count),
        type: "bar",
        barMaxWidth: 42,
        itemStyle: {
          color: "#465FFF",
          borderRadius: [10, 10, 4, 4]
        }
      }]
    });
    const resize = () => chart.resize();
    window.addEventListener("resize", resize);
    const observer = typeof ResizeObserver === "undefined" ? undefined : new ResizeObserver(resize);
    observer?.observe(container.current);
    return () => {
      window.removeEventListener("resize", resize);
      observer?.disconnect();
      chart.dispose();
    };
  }, [data, labels]);

  return (
    <Card className="metric-card dashboard-chart-card" title="Phân bố trạng thái đề tài" loading={loading}>
      {!data.length ? <Empty description="Chưa có dữ liệu trạng thái đề tài trong kỳ này" /> : (
        <>
          <div
            ref={container}
            role="img"
            aria-label="Biểu đồ phân bố trạng thái đề tài; số liệu chi tiết nằm trong bảng bên dưới"
            className="dashboard-chart"
          />
          <Table
            className="dashboard-chart-summary"
            size="small"
            pagination={false}
            rowKey="key"
            dataSource={data}
            columns={[
              { title: "Trạng thái", render: (_, item) => statusLabels[item.key] ?? item.key },
              { title: "Số đề tài", dataIndex: "count" }
            ]}
          />
        </>
      )}
    </Card>
  );
}
