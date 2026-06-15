import { Alert, Button, Card, Drawer, Flex, Input, Select, Space, Table, Tag, Typography } from "antd";
import type { ColumnsType } from "antd/es/table";
import { useState } from "react";
import { useParams, useSearchParams } from "react-router-dom";
import type { StaffRole } from "../../auth/types/staff-user";
import type { TopicSummary } from "../api/topic-api";
import {
  useApproveTopicMutation,
  useAttachmentMutations,
  useCourseTopicsQuery,
  useDeleteTopicMutation,
  useRejectTopicMutation,
  useSaveTopicMutation,
  useTopicCourseQuery,
  useTopicDetailQuery,
  useTopicExcelPreviewMutation,
  useTopicExcelUploadMutation,
  useTopicRowsImportMutation,
  useTopicTemplateDownloadMutation
} from "../api/use-topic-queries";
import { CustomTopicReviewPanel } from "../components/custom-topic-review-panel";
import { TopicAttachmentManager } from "../components/topic-attachment-manager";
import { TopicDeleteModal } from "../components/topic-delete-modal";
import { TopicExcelUploadModal } from "../components/topic-excel-upload-modal";
import { TopicFormDrawer } from "../components/topic-form-drawer";

interface Props {
  role: Extract<StaffRole, "admin" | "lecturer">;
}

export function CourseTopicWorkspacePage({ role }: Props) {
  const { courseId = "" } = useParams();
  const [searchParams] = useSearchParams();
  const reviewTopicId = searchParams.get("reviewTopic") ?? undefined;
  const [proposer, setProposer] = useState("");
  const [status, setStatus] = useState<string>();
  const [custom, setCustom] = useState<boolean>();
  const [capacity, setCapacity] = useState<boolean>();
  const [page, setPage] = useState(0);
  const [pendingPage, setPendingPage] = useState(0);
  const [detailId, setDetailId] = useState<string>();
  const [editingId, setEditingId] = useState<string>();
  const [creating, setCreating] = useState(false);
  const [uploadingTopics, setUploadingTopics] = useState(false);
  const [deleting, setDeleting] = useState<TopicSummary>();
  const topics = useCourseTopicsQuery(courseId, {
    status, isCustom: custom, hasCapacity: capacity, proposer: proposer || undefined, page, size: 10
  });
  const pendingTopics = useCourseTopicsQuery(courseId, { status: "pending", isCustom: true, page: pendingPage, size: 10 });
  const course = useTopicCourseQuery(courseId);
  const detail = useTopicDetailQuery(detailId ?? editingId);
  const reviewTarget = useTopicDetailQuery(reviewTopicId);
  const save = useSaveTopicMutation(courseId);
  const approve = useApproveTopicMutation(courseId);
  const reject = useRejectTopicMutation(courseId);
  const remove = useDeleteTopicMutation(courseId);
  const uploadTopics = useTopicExcelUploadMutation(courseId);
  const previewTopics = useTopicExcelPreviewMutation(courseId);
  const importTopicRows = useTopicRowsImportMutation(courseId);
  const downloadTemplate = useTopicTemplateDownloadMutation(courseId);
  const attachments = useAttachmentMutations(courseId, detailId ?? "");
  const assignedLecturerId = course.data?.lecturerIds[0];
  const reviewTopics = reviewTarget.data?.status === "pending" && reviewTarget.data.isCustom &&
      !(pendingTopics.data?.items ?? []).some((topic) => topic.id === reviewTarget.data?.id)
    ? [reviewTarget.data, ...(pendingTopics.data?.items ?? [])]
    : pendingTopics.data?.items ?? [];
  const statusLabels: Record<string, string> = { pending: "Chờ duyệt", approved: "Đã duyệt", rejected: "Từ chối" };
  const difficultyLabels: Record<string, string> = { easy: "Dễ", medium: "Trung bình", hard: "Khó" };

  const columns: ColumnsType<TopicSummary> = [
    { title: "Đề tài", dataIndex: "title" },
    { title: "Độ khó", render: (_, topic) => difficultyLabels[topic.difficulty] ?? topic.difficulty },
    { title: "Sức chứa", render: (_, topic) => `${topic.currentGroups}/${topic.maxGroups}` },
    { title: "Nhóm đề xuất", render: (_, topic) => topic.proposingGroupName ?? "-" },
    {
      title: "Trạng thái",
      render: (_, topic) => <Tag color={{ pending: "orange", approved: "green", rejected: "red" }[topic.status]}>
        {statusLabels[topic.status] ?? topic.status}
      </Tag>
    },
    {
      title: "Thao tác",
      render: (_, topic) => (
        <Space wrap>
          <Button onClick={() => setDetailId(topic.id)}>Chi tiết</Button>
          <Button onClick={() => setEditingId(topic.id)}>Sửa</Button>
          <Button danger onClick={() => setDeleting(topic)}>Xóa</Button>
        </Space>
      )
    }
  ];
  return (
    <>
      <Flex justify="space-between" align="center" className="page-header">
        <div>
          <Typography.Title level={2}>Không gian đề tài</Typography.Title>
          <Typography.Text type="secondary">Quản lý đề tài đã duyệt và xét duyệt đề xuất từ sinh viên.</Typography.Text>
        </div>
        <Space wrap>
          <Button disabled={role === "admin" && !assignedLecturerId} onClick={() => setUploadingTopics(true)}>
            Upload đề tài
          </Button>
          <Button type="primary" disabled={role === "admin" && !assignedLecturerId}
            onClick={() => setCreating(true)}>Tạo đề tài</Button>
        </Space>
      </Flex>
      {(topics.isError || pendingTopics.isError) && <Alert showIcon type="error" message="Không thể tải danh sách đề tài" />}
      {role === "admin" && course.data && !assignedLecturerId &&
        <Alert showIcon type="warning" message="Cần phân công giảng viên trước khi tạo đề tài cho khóa học này." />}
      {detail.isError && editingId && <Alert showIcon type="error" message="Không thể tải đề tài để chỉnh sửa" />}
      {reviewTopicId && reviewTarget.isError && <Alert showIcon type="error" message="Không thể tải đề xuất được chọn" />}
      {reviewTopicId && reviewTarget.data && (reviewTarget.data.status !== "pending" || !reviewTarget.data.isCustom) &&
        <Alert showIcon type="info" message="Đề xuất này không còn cần xét duyệt." />}
      {(approve.isError || reject.isError) && <Alert showIcon type="error" message="Không thể xét duyệt đề tài tự đề xuất" />}
      <Card className="metric-card">
        <div className="responsive-filter-bar">
          <Input.Search aria-label="Lọc theo nhóm đề xuất" placeholder="Nhóm đề xuất" onSearch={(value) => { setProposer(value); setPage(0); }} />
          <Select aria-label="Lọc theo trạng thái" allowClear placeholder="Tất cả trạng thái" onChange={(value) => { setStatus(value); setPage(0); }}
            options={["pending", "approved", "rejected"].map((value) => ({ value, label: statusLabels[value] }))} />
          <Select aria-label="Lọc theo nguồn đề tài" allowClear placeholder="Tất cả nguồn" onChange={(value) => { setCustom(value); setPage(0); }}
            options={[{ value: true, label: "Sinh viên đề xuất" }, { value: false, label: "Giảng viên tạo" }]} />
          <Select aria-label="Lọc theo sức chứa" allowClear placeholder="Tất cả sức chứa" onChange={(value) => { setCapacity(value); setPage(0); }}
            options={[{ value: true, label: "Còn chỗ" }, { value: false, label: "Đã đầy" }]} />
        </div>
        <Table rowKey="id" loading={topics.isLoading} columns={columns} dataSource={topics.data?.items ?? []}
          pagination={{ pageSize: 10, current: page + 1, total: topics.data?.totalElements }}
          scroll={{ x: 900 }}
          onChange={(pagination) => setPage((pagination.current ?? 1) - 1)} />
      </Card>
      <Card className="metric-card">
        <CustomTopicReviewPanel topics={reviewTopics} page={pendingPage} focusTopicId={reviewTopicId}
          total={pendingTopics.data?.totalElements ?? 0} onPageChange={setPendingPage}
          pending={approve.isPending || reject.isPending}
          onApprove={(topicId) => approve.mutateAsync(topicId)}
          onReject={(topicId, reason) => reject.mutateAsync({ topicId, reason })} />
      </Card>
      <TopicFormDrawer open={creating || (!!editingId && !!detail.data)} topic={editingId ? detail.data : undefined}
        pending={save.isPending} onClose={() => { setCreating(false); setEditingId(undefined); }}
        onSave={async (payload) => {
          if (role === "admin" && !editingId && !assignedLecturerId) {
            throw new Error("Cần phân công giảng viên trước khi tạo đề tài.");
          }
          await save.mutateAsync({
            topicId: editingId,
            payload: role === "admin" && !editingId
              ? { ...payload, lecturerId: assignedLecturerId }
              : payload
          });
          setCreating(false);
          setEditingId(undefined);
        }} />
      <TopicExcelUploadModal
        open={uploadingTopics}
        uploading={uploadTopics.isPending || importTopicRows.isPending}
        previewing={previewTopics.isPending}
        downloading={downloadTemplate.isPending}
        onCancel={() => setUploadingTopics(false)}
        onDownloadTemplate={() => downloadTemplate.mutateAsync()}
        onPreview={(file) => previewTopics.mutateAsync(file)}
        onImportRows={(rows) => importTopicRows.mutateAsync(rows)}
        onUpload={async (file) => {
          const result = await uploadTopics.mutateAsync(file);
          if (result.failedCount === 0) setUploadingTopics(false);
          return result;
        }}
      />
      <TopicDeleteModal open={!!deleting} topicTitle={deleting?.title ?? ""}
        pending={remove.isPending} onCancel={() => setDeleting(undefined)}
        onDelete={async (reason) => {
          await remove.mutateAsync({ topicId: deleting!.id, reason });
          setDeleting(undefined);
        }} />
      <Drawer title={detail.data?.title ?? "Chi tiết đề tài"} open={!!detailId} width={560} onClose={() => setDetailId(undefined)}>
        {detail.data && <TopicAttachmentManager topicId={detail.data.id} attachments={detail.data.attachments ?? []}
          pending={attachments.add.isPending || attachments.remove.isPending}
          onUpload={(file) => attachments.add.mutateAsync(file)}
          onDelete={(attachment) => attachments.remove.mutateAsync(attachment)} />}
      </Drawer>
    </>
  );
}
