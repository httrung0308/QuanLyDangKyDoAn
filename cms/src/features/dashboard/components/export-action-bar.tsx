import { Button, Card, Select, Space, Typography } from "antd";
import type { DashboardCourse, ReportType } from "../api/dashboard-api";

interface Props {
  courses: DashboardCourse[];
  selectedCourseId?: string;
  filterLabel: string;
  exporting: boolean;
  onCourseChange: (courseId: string) => void;
  onExport: (courseId: string, type: ReportType) => void;
}

export function ExportActionBar({
  courses, selectedCourseId, filterLabel, exporting, onCourseChange, onExport
}: Props) {
  const reportLabels: Record<ReportType, string> = {
    topics: "Đề tài",
    groups: "Nhóm",
    roster: "Danh sách lớp"
  };

  return (
    <Card className="metric-card dashboard-export-card" title="Xuất báo cáo">
      <Space direction="vertical" size={12} style={{ width: "100%" }}>
        <Typography.Text type="secondary">Chọn khóa học trong phạm vi: {filterLabel}</Typography.Text>
        <Select
          aria-label="Khóa học để xuất báo cáo"
          placeholder="Chọn khóa học đang hiển thị"
          value={selectedCourseId}
          options={courses.map((course) => ({ value: course.courseId, label: `${course.courseCode} - ${course.courseName}` }))}
          onChange={onCourseChange}
          style={{ width: "100%" }}
        />
        <Space wrap className="responsive-actions">
          {(["topics", "groups", "roster"] as ReportType[]).map((type) => (
            <Button
              key={type}
              disabled={!selectedCourseId}
              loading={exporting}
              onClick={() => selectedCourseId && onExport(selectedCourseId, type)}
            >
              Xuất {reportLabels[type]}
            </Button>
          ))}
        </Space>
      </Space>
    </Card>
  );
}
