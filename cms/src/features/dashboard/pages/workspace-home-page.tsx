import { Card, Col, Row, Typography } from "antd";
import type { StaffRole } from "../../auth/types/staff-user";

interface WorkspaceHomePageProps {
  role: Extract<StaffRole, "admin" | "lecturer">;
}

export function WorkspaceHomePage({ role }: WorkspaceHomePageProps) {
  const audience = role === "admin" ? "vận hành hệ thống" : "khóa học được phân công";
  return (
    <>
      <Typography.Title level={2}>Tổng quan</Typography.Title>
      <Row gutter={[16, 16]}>
        <Col xs={24} md={8}>
          <Card className="metric-card" title="Không gian làm việc">
            <div className="metric-value">SẴN SÀNG</div>
            <Typography.Text type="secondary">Sẵn sàng cho {audience}</Typography.Text>
          </Card>
        </Col>
        <Col xs={24} md={16}>
          <Card className="metric-card" title="Nền tảng đã kết nối">
            <Typography.Paragraph>
              Đăng nhập, phân quyền vai trò và bố cục bảo vệ đã kết nối với hồ sơ nhân sự từ máy chủ.
            </Typography.Paragraph>
          </Card>
        </Col>
      </Row>
    </>
  );
}
