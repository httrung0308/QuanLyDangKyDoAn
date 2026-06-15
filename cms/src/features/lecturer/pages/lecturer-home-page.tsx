import { Alert, Card, Col, Empty, Row, Space, Tag, Typography } from "antd";
import { Link } from "react-router-dom";
import { useLecturerCoursesQuery } from "../api/use-topic-queries";

export function LecturerHomePage() {
  const courses = useLecturerCoursesQuery();

  return (
    <>
      <Typography.Title level={2}>Khóa học của tôi</Typography.Title>
      <Typography.Text type="secondary">Mở khóa học được phân công để quản lý đề tài và đề xuất của sinh viên.</Typography.Text>
      {courses.isError && <Alert showIcon type="error" message="Không thể tải khóa học được phân công" />}
      {!courses.isLoading && !courses.data?.items.length && <Empty description="Chưa có khóa học được phân công" />}
      <Row gutter={[16, 16]}>
        {courses.data?.items.map((course) => (
          <Col key={course.id} xs={24} lg={12}>
            <Card className="metric-card" title={`${course.code} - ${course.name}`}>
              <Space direction="vertical" style={{ width: "100%" }}>
                <Typography.Text>{course.semester} {course.academicYear}</Typography.Text>
                <Tag color={course.allowCustomTopic ? "cyan" : "default"}>
                  Đề tài tự đề xuất {course.allowCustomTopic ? "đang bật" : "đang tắt"}
                </Tag>
                <Space>
                  <Link className="cms-action-link primary" to={`/lecturer/courses/${course.id}/topics`}>Mở đề tài</Link>
                  <Link className="cms-action-link" to={`/lecturer/courses/${course.id}/groups`}>Nhóm</Link>
                </Space>
              </Space>
            </Card>
          </Col>
        ))}
      </Row>
    </>
  );
}
