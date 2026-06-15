import { Button, Card, Table, Tag } from "antd";
import type { DashboardCourse } from "../api/dashboard-api";

interface Props {
  courses: DashboardCourse[];
  loading: boolean;
  page: number;
  total: number;
  onPageChange: (page: number) => void;
  onSelectForReports: (courseId: string) => void;
}

export function DashboardCourseTable({
  courses, loading, page, total, onPageChange, onSelectForReports
}: Props) {
  return (
    <Card className="metric-card dashboard-table-card" title="Danh sách khóa học mới nhất">
      <Table
        rowKey="courseId"
        dataSource={courses}
        loading={loading}
        columns={[
          { title: "Khóa học", render: (_, course) => `${course.courseCode} - ${course.courseName}` },
          { title: "Học kỳ", render: (_, course) => `${course.semester} ${course.academicYear}` },
          { title: "Đề tài chờ duyệt", dataIndex: "pendingCustomTopics", render: (count: number) => <Tag color={count ? "warning" : "success"}>{count}</Tag> },
          { title: "Báo cáo", render: (_, course) => <Button onClick={() => onSelectForReports(course.courseId)}>Chọn</Button> }
        ]}
        scroll={{ x: 760 }}
        pagination={{
          current: page + 1,
          pageSize: 10,
          total,
          showSizeChanger: false,
          onChange: (nextPage) => onPageChange(nextPage - 1)
        }}
      />
    </Card>
  );
}
