import { Alert, Card, Col, Row, Space, Typography, message } from "antd";
import { lazy, Suspense, useState } from "react";
import {
  saveReportFile,
  type ReportType
} from "../api/dashboard-api";
import {
  useCourseReportMutation,
  useDashboardCoursesQuery,
  useDashboardSummaryQuery
} from "../api/use-dashboard-queries";
import { DashboardCourseTable } from "../components/dashboard-course-table";
import { ExportActionBar } from "../components/export-action-bar";
import { KpiCardGrid } from "../components/kpi-card-grid";
import { WorkflowAlertPanel } from "../components/workflow-alert-panel";

const WorkflowDistributionChart = lazy(() => import("../components/workflow-distribution-chart")
  .then((module) => ({ default: module.WorkflowDistributionChart })));

interface Props {
  role: "admin" | "lecturer";
}

export function StaffDashboardPage({ role }: Props) {
  const [page, setPage] = useState(0);
  const [selectedCourseId, setSelectedCourseId] = useState<string>();
  const summary = useDashboardSummaryQuery({});
  const courses = useDashboardCoursesQuery({}, page);
  const report = useCourseReportMutation();

  const visibleCourses = courses.data?.items ?? [];
  const reportCourseId = visibleCourses.some((course) => course.courseId === selectedCourseId)
    ? selectedCourseId
    : visibleCourses[0]?.courseId;

  const exportReport = async (courseId: string, type: ReportType) => {
    try {
      const blob = await report.mutateAsync({ courseId, type });
      saveReportFile(blob, courseId, type);
    } catch {
      void message.error("Không thể tải báo cáo");
    }
  };
  const filterLabel = "tất cả học kỳ đang hoạt động";

  return (
    <Space direction="vertical" size={24} style={{ width: "100%" }} className="dashboard-page">
      <div className="page-header">
        <div>
          <Typography.Title level={2}>{role === "admin" ? "Bảng điều hành quản trị" : "Bảng điều hành giảng viên"}</Typography.Title>
          <Typography.Text type="secondary">Theo dõi khóa học, đề tài, nhóm sinh viên và xuất báo cáo theo quyền hiện tại.</Typography.Text>
        </div>
      </div>
      {(summary.isError || courses.isError) && <Alert type="error" message="Không thể tải dữ liệu tổng quan" showIcon />}
      {!summary.isError && (
        <>
          <KpiCardGrid role={role} summary={summary.data} loading={summary.isLoading} />
          <Row gutter={[16, 16]}>
            <Col xs={24} xl={16}>
              <Suspense fallback={<Card className="metric-card dashboard-chart-card" loading />}>
                <WorkflowDistributionChart data={summary.data?.topicStatusCounts} loading={summary.isLoading} />
              </Suspense>
            </Col>
            <Col xs={24} xl={8}>
              <WorkflowAlertPanel summary={summary.data} loading={summary.isLoading} />
            </Col>
          </Row>
        </>
      )}
      <Row gutter={[16, 16]}>
        <Col xs={24} xl={16}>
          <DashboardCourseTable
            courses={visibleCourses}
            loading={courses.isLoading}
            page={page}
            total={courses.data?.totalElements ?? 0}
            onPageChange={setPage}
            onSelectForReports={setSelectedCourseId}
          />
        </Col>
        <Col xs={24} xl={8}>
          <ExportActionBar
            courses={visibleCourses}
            selectedCourseId={reportCourseId}
            filterLabel={filterLabel}
            exporting={report.isPending}
            onCourseChange={setSelectedCourseId}
            onExport={(courseId, type) => void exportReport(courseId, type)}
          />
        </Col>
      </Row>
    </Space>
  );
}
