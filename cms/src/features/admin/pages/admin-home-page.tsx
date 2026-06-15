import { Alert, Card, Col, Row, Skeleton, Typography } from "antd";
import { Link } from "react-router-dom";
import { useAdminStatsQuery } from "../api/use-admin-queries";

const metrics = [
  ["students", "Sinh viên"],
  ["lecturers", "Giảng viên"],
  ["activeCourses", "Khóa học đang mở"],
  ["pendingRegistrations", "Đăng ký chờ xử lý"]
] as const;

export function AdminHomePage() {
  const stats = useAdminStatsQuery();

  if (stats.isLoading) return <Skeleton active />;
  if (stats.isError) return <Alert type="error" message="Không thể tải bảng điều hành quản trị" showIcon />;

  return (
    <>
      <Typography.Title level={2}>Điều hành quản trị</Typography.Title>
      <Row gutter={[16, 16]}>
        {metrics.map(([key, label]) => (
          <Col xs={24} md={6} key={key}>
            <Card className="metric-card" title={label}>
              <div className="metric-value">{stats.data?.[key] ?? 0}</div>
            </Card>
          </Col>
        ))}
      </Row>
      <Row gutter={[16, 16]}>
        <Col xs={24} md={12}>
          <Card className="metric-card" title="Thiết lập khóa học">
            <Typography.Paragraph>
              Tạo khóa học, phân công giảng viên và bật quy trình sinh viên tự đề xuất đề tài.
            </Typography.Paragraph>
            <Link to="/admin/courses">Quản lý khóa học</Link>
          </Card>
        </Col>
        <Col xs={24} md={12}>
          <Card className="metric-card" title="Tài khoản">
            <Typography.Paragraph>
              Cấp tài khoản giảng viên và kiểm soát trạng thái truy cập của sinh viên, nhân sự.
            </Typography.Paragraph>
            <Link to="/admin/lecturers">Quản lý tài khoản</Link>
          </Card>
        </Col>
      </Row>
    </>
  );
}
