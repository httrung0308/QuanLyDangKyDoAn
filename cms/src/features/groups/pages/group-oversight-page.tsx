import { Alert, Card, Col, Flex, Row, Statistic, Typography } from "antd";
import { useState } from "react";
import { useParams } from "react-router-dom";
import type { StaffRole } from "../../auth/types/staff-user";
import {
  useCourseGroupsQuery,
  useCourseWorkflowQuery,
  useGroupAuditQuery,
  useUngroupedStudentsQuery
} from "../api/use-group-oversight-queries";
import { GroupAuditDrawer } from "../components/group-audit-drawer";
import { GroupMatrixTable } from "../components/group-matrix-table";
import { UngroupedStudentsPanel } from "../components/ungrouped-students-panel";

interface Props {
  role: Extract<StaffRole, "admin" | "lecturer">;
}

export function GroupOversightPage({ role }: Props) {
  const { courseId = "" } = useParams();
  const [groupPage, setGroupPage] = useState(0);
  const [ungroupedPage, setUngroupedPage] = useState(0);
  const [auditGroupId, setAuditGroupId] = useState<string>();
  const workflow = useCourseWorkflowQuery(courseId);
  const groups = useCourseGroupsQuery(courseId, groupPage);
  const ungrouped = useUngroupedStudentsQuery(courseId, ungroupedPage);
  const audit = useGroupAuditQuery(courseId, auditGroupId);
  const topicPath = role === "admin"
    ? `/admin/courses/${courseId}/topics`
    : `/lecturer/courses/${courseId}/topics`;

  return (
    <>
      <Flex vertical className="page-header">
        <Typography.Title level={2}>Theo dõi nhóm</Typography.Title>
        <Typography.Text type="secondary">
          Theo dõi quá trình lập nhóm và gắn đề tài. Đăng ký đã duyệt được áp dụng tự động.
        </Typography.Text>
      </Flex>
      {(workflow.isError || groups.isError || ungrouped.isError) &&
        <Alert showIcon type="error" message="Không thể tải dữ liệu theo dõi nhóm" />}
      <Row gutter={[16, 16]}>
        <Col xs={24} md={8}><Card className="metric-card"><Statistic title="Nhóm đang lập" value={workflow.data?.formingGroups ?? 0} /></Card></Col>
        <Col xs={24} md={8}><Card className="metric-card"><Statistic title="Nhóm đã đăng ký" value={workflow.data?.registeredGroups ?? 0} /></Card></Col>
        <Col xs={24} md={8}><Card className="metric-card"><Statistic title="Đề xuất chờ duyệt" value={workflow.data?.pendingCustomTopics ?? 0} /></Card></Col>
      </Row>
      <Card className="metric-card" title="Nhóm trong khóa học và đề tài đã gắn">
        <GroupMatrixTable rows={groups.data?.items ?? []} loading={groups.isLoading} page={groupPage}
          total={groups.data?.totalElements ?? 0} topicWorkspacePath={topicPath}
          onPageChange={setGroupPage} onInspect={setAuditGroupId} />
      </Card>
      <UngroupedStudentsPanel students={ungrouped.data?.items ?? []} loading={ungrouped.isLoading}
        page={ungroupedPage} total={ungrouped.data?.totalElements ?? 0} onPageChange={setUngroupedPage} />
      <GroupAuditDrawer open={!!auditGroupId} loading={audit.isLoading} group={audit.data}
        onClose={() => setAuditGroupId(undefined)} />
    </>
  );
}
