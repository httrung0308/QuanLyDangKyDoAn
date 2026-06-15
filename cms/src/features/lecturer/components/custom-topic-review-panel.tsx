import { Alert, Button, Input, List, Modal, Pagination, Space, Tag, Typography } from "antd";
import { useState } from "react";
import type { TopicSummary } from "../api/topic-api";

interface Props {
  topics: TopicSummary[];
  page?: number;
  total?: number;
  focusTopicId?: string;
  pending?: boolean;
  onPageChange?: (page: number) => void;
  onApprove: (topicId: string) => Promise<unknown> | void;
  onReject: (topicId: string, reason: string) => Promise<unknown> | void;
}

export function CustomTopicReviewPanel({
  topics, page = 0, total = topics.length, focusTopicId, pending, onPageChange, onApprove, onReject
}: Props) {
  const [rejecting, setRejecting] = useState<TopicSummary>();
  const [reason, setReason] = useState("");
  const [reasonRequired, setReasonRequired] = useState(false);
  const [failure, setFailure] = useState(false);

  async function approve(topicId: string) {
    try {
      await onApprove(topicId);
      setFailure(false);
    } catch {
      setFailure(true);
    }
  }

  async function reject() {
    if (!reason.trim()) {
      setReasonRequired(true);
      return;
    }
    try {
      await onReject(rejecting!.id, reason.trim());
      setFailure(false);
      setRejecting(undefined);
      setReason("");
      setReasonRequired(false);
    } catch {
      setFailure(true);
    }
  }

  return (
    <>
      <Typography.Title level={4}>Xét duyệt đề tài tự đề xuất</Typography.Title>
      {failure && <Alert type="error" message="Không thể xét duyệt đề tài tự đề xuất" showIcon />}
      <List dataSource={topics} locale={{ emptyText: "Không có đề tài tự đề xuất đang chờ duyệt" }} renderItem={(topic) => (
        <List.Item actions={[
          <Button type="primary" loading={pending} onClick={() => void approve(topic.id)}>Duyệt</Button>,
          <Button danger onClick={() => setRejecting(topic)}>Từ chối</Button>
        ]}>
          <Space direction="vertical" size={2}>
            <Typography.Text strong>{topic.title}</Typography.Text>
            <Typography.Text type="secondary">{topic.proposingGroupName ?? "Chưa có thông tin nhóm đề xuất"}</Typography.Text>
            <Tag color="orange">Đề tài tự đề xuất chờ duyệt</Tag>
            {topic.id === focusTopicId && <Tag color="cyan">Được chọn từ trang nhóm</Tag>}
          </Space>
        </List.Item>
      )} />
      {total > 10 && <Pagination current={page + 1} pageSize={10} total={total}
        onChange={(nextPage) => onPageChange?.(nextPage - 1)} />}
      <Modal title="Từ chối đề tài tự đề xuất" open={!!rejecting} onCancel={() => setRejecting(undefined)}
        okText="Từ chối đề tài" cancelText="Hủy" okButtonProps={{ danger: true }} onOk={() => void reject()}>
        {reasonRequired && <Alert type="error" message="Cần nhập lý do từ chối" showIcon />}
        <Input.TextArea aria-label="Lý do từ chối" rows={4} value={reason}
          onChange={(event) => setReason(event.target.value)} />
      </Modal>
    </>
  );
}
