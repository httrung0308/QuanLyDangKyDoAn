import { BookOutlined, CheckCircleOutlined, ClockCircleOutlined } from "@ant-design/icons";
import { Card, Col, Row, Statistic, Tag } from "antd";
import type { DashboardSummary } from "../api/dashboard-api";

interface Props {
  role: "admin" | "lecturer";
  summary?: DashboardSummary;
  loading?: boolean;
}

export function KpiCardGrid({ role, summary, loading = false }: Props) {
  const cards = [
    [role === "admin" ? "Khóa học đang mở" : "Khóa học phụ trách", summary?.activeCourses ?? 0, <BookOutlined />, "Đang mở"],
    ["Tổng đề tài", summary?.totalTopics ?? 0, <CheckCircleOutlined />, "Đã ghi nhận"],
    ["Đề tài chờ duyệt", summary?.pendingCustomTopics ?? 0, <ClockCircleOutlined />, "Cần xử lý"]
  ] as const;

  return (
    <Row gutter={[16, 16]}>
      {cards.map(([label, value, icon, chip]) => (
        <Col key={label} xs={24} md={8}>
          <Card className="metric-card dashboard-kpi-card" loading={loading}>
            <div className="dashboard-kpi-icon">{icon}</div>
            <Statistic className="dashboard-stat" title={label} value={value} />
            <Tag className="dashboard-kpi-chip">{chip}</Tag>
          </Card>
        </Col>
      ))}
    </Row>
  );
}
