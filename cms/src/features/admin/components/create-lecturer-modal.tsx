import { Alert, Button, Form, Input, Modal, Space, Typography } from "antd";
import { useEffect, useState } from "react";
import type { LecturerPayload, LecturerSecret } from "../api/admin-api";

interface CreateLecturerModalProps {
  open: boolean;
  creating?: boolean;
  onClose: () => void;
  onCreate: (payload: LecturerPayload) => Promise<LecturerSecret>;
}

export function CreateLecturerModal({ open, creating = false, onClose, onCreate }: CreateLecturerModalProps) {
  const [form] = Form.useForm<LecturerPayload>();
  const [secret, setSecret] = useState<LecturerSecret | null>(null);
  const [revealed, setRevealed] = useState(false);
  const [error, setError] = useState<string>();

  useEffect(() => {
    if (!open) {
      setSecret(null);
      setRevealed(false);
      setError(undefined);
      form.resetFields();
    }
  }, [form, open]);

  async function handleCreate(values: LecturerPayload) {
    setError(undefined);
    try {
      const created = await onCreate(values);
      setSecret(created);
      setRevealed(false);
      form.resetFields();
    } catch {
      setError("Không thể tạo tài khoản giảng viên. Kiểm tra thông tin và thử lại.");
    }
  }

  return (
    <Modal title="Tạo giảng viên" open={open} onCancel={onClose} footer={null} destroyOnHidden>
      <Form form={form} layout="vertical" onFinish={handleCreate}>
        {error && <Alert showIcon type="error" message="Tạo giảng viên thất bại" description={error} style={{ marginBottom: 16 }} />}
        <Form.Item label="Email" name="email" rules={[{ required: true }, { type: "email" }]}>
          <Input autoComplete="off" />
        </Form.Item>
        <Form.Item label="Họ tên" name="fullName" rules={[{ required: true }]}>
          <Input autoComplete="off" />
        </Form.Item>
        <Form.Item label="Khoa" name="faculty" rules={[{ required: true }]}>
          <Input />
        </Form.Item>
        <Form.Item label="Số điện thoại" name="phone">
          <Input />
        </Form.Item>
        <Button type="primary" htmlType="submit" loading={creating}>Tạo giảng viên</Button>
      </Form>

      {secret && (
        <Alert
          style={{ marginTop: 16 }}
          type="warning"
          showIcon
          message="Đã tạo mật khẩu tạm"
          description={
            <Space direction="vertical">
              <Typography.Text>
                Sao chép ngay. CMS sẽ không lưu lại mật khẩu này sau khi đóng hộp thoại.
              </Typography.Text>
              <Typography.Text code>{revealed ? secret.tempPassword : "••••••••••••"}</Typography.Text>
              <Space>
                <Button onClick={() => setRevealed((value) => !value)}>
                  {revealed ? "Ẩn mật khẩu" : "Hiện mật khẩu"}
                </Button>
                <Button onClick={() => void navigator.clipboard?.writeText(secret.tempPassword)}>Sao chép</Button>
              </Space>
            </Space>
          }
        />
      )}
    </Modal>
  );
}
