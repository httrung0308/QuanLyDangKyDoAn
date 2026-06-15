import { DeleteOutlined, LinkOutlined, PlusOutlined } from "@ant-design/icons";
import { Alert, Button, List, Space, Typography } from "antd";
import { useState } from "react";
import type { TopicAttachment } from "../api/topic-api";

interface Props {
  topicId: string;
  attachments: TopicAttachment[];
  pending?: boolean;
  onUpload: (file: File) => Promise<unknown> | void;
  onDelete: (attachment: TopicAttachment) => Promise<unknown> | void;
}

export function TopicAttachmentManager({ attachments, pending, onUpload, onDelete }: Props) {
  const [file, setFile] = useState<File>();
  const [failure, setFailure] = useState(false);

  async function upload() {
    if (!file) return;
    try {
      await onUpload(file);
      setFailure(false);
      setFile(undefined);
    } catch {
      setFailure(true);
    }
  }

  async function remove(attachment: TopicAttachment) {
    try {
      await onDelete(attachment);
      setFailure(false);
    } catch {
      setFailure(true);
    }
  }

  return (
    <Space direction="vertical" size={16} style={{ width: "100%" }}>
      <Typography.Title level={5}>Tệp đính kèm</Typography.Title>
      <Typography.Text type="secondary">Đề bài, tiêu chí chấm và tài liệu tham khảo của đề tài.</Typography.Text>
      {failure && <Alert type="error" message="Không thể cập nhật tệp đính kèm" showIcon />}
      <List dataSource={attachments} locale={{ emptyText: "Chưa có tệp đính kèm" }} renderItem={(attachment) => (
        <List.Item actions={[
          <Button aria-label={`Xóa ${attachment.fileName}`} danger type="text" icon={<DeleteOutlined />}
            onClick={() => void remove(attachment)} />
        ]}>
          <a href={attachment.downloadUrl} target="_blank" rel="noreferrer">
            <LinkOutlined /> {attachment.fileName}
          </a>
        </List.Item>
      )} />
      <label>
        <Typography.Text>Tệp đính kèm</Typography.Text>
        <input aria-label="Tệp đính kèm" type="file" accept=".pdf,.docx,.pptx,.jpg,.jpeg,.png,.zip"
          onChange={(event) => setFile(event.target.files?.[0])} />
      </label>
      {file && <Typography.Text type="secondary">Đã chọn: {file.name}</Typography.Text>}
      <Button icon={<PlusOutlined />} disabled={!file} loading={pending} onClick={() => void upload()}>
        Tải tệp lên
      </Button>
    </Space>
  );
}
