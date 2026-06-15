import { Card, Typography } from "antd";

interface FoundationPlaceholderPageProps {
  title: string;
}

export function FoundationPlaceholderPage({ title }: FoundationPlaceholderPageProps) {
  return (
    <Card className="metric-card">
      <Typography.Title level={3}>{title}</Typography.Title>
      <Typography.Text type="secondary">
        Chức năng dữ liệu sẽ được bật trong giai đoạn triển khai tương ứng.
      </Typography.Text>
    </Card>
  );
}
