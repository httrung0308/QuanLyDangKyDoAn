import { Alert, Form, Input, Modal } from "antd";
import { useEffect, useState } from "react";

interface Props {
  open: boolean;
  topicTitle: string;
  pending?: boolean;
  onCancel: () => void;
  onDelete: (reason?: string) => Promise<unknown> | void;
}

export function TopicDeleteModal({ open, topicTitle, pending, onCancel, onDelete }: Props) {
  const [form] = Form.useForm();
  const [failure, setFailure] = useState(false);

  useEffect(() => {
    if (!open) form.resetFields();
    setFailure(false);
  }, [form, open]);

  async function confirm() {
    try {
      const value = await form.validateFields();
      await onDelete(value.reason?.trim() || undefined);
    } catch (error) {
      if (!(error && typeof error === "object" && "errorFields" in error)) setFailure(true);
    }
  }

  return (
    <Modal title={`Xóa ${topicTitle}`} open={open} onCancel={onCancel} onOk={() => void confirm()}
      okText="Xóa đề tài" cancelText="Hủy" confirmLoading={pending} okButtonProps={{ danger: true }}>
      {failure && <Alert type="error" message="Không thể xóa đề tài" showIcon />}
      <p>Thao tác này xóa đề tài khỏi khóa học và không thể hoàn tác.</p>
      <Form form={form} layout="vertical">
        <Form.Item label="Lý do hủy" name="reason"
          rules={[{ required: true, whitespace: true, message: "Cần nhập lý do hủy" }]}>
          <Input.TextArea rows={3} />
        </Form.Item>
      </Form>
    </Modal>
  );
}
