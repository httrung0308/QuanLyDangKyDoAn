import { Alert, Card, Empty, Space, Typography } from "antd";
import type { DashboardSummary } from "../api/dashboard-api";

interface Props {
  summary?: DashboardSummary;
  loading?: boolean;
}

export function WorkflowAlertPanel({ summary, loading = false }: Props) {
  const alerts = [
    summary?.pendingCustomTopics ? `${summary.pendingCustomTopics} đề tài tự đề xuất đang chờ duyệt` : undefined,
    summary?.formingGroups ? `${summary.formingGroups} nhóm vẫn đang lập nhóm` : undefined,
    summary?.registeredGroups ? `${summary.registeredGroups} nhóm đã đăng ký đề tài` : undefined
  ].filter(Boolean) as string[];

  return (
    <Card className="metric-card dashboard-alert-panel" title="Việc cần chú ý" loading={loading}>
      {!alerts.length ? <Empty image={Empty.PRESENTED_IMAGE_SIMPLE} description="Không có cảnh báo quy trình" /> : (
        <Space direction="vertical" size={12} style={{ width: "100%" }}>
          {alerts.map((message) => (
            <Alert key={message} className="dashboard-alert" type="warning" message={message} showIcon />
          ))}
          <Typography.Text type="secondary">Số liệu được tổng hợp theo quyền truy cập hiện tại.</Typography.Text>
        </Space>
      )}
    </Card>
  );
}
