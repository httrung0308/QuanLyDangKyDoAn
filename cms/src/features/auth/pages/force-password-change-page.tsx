import { Alert, Button, Form, Input, Typography } from "antd";
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { currentUserQueryRoot } from "../api/current-user-query-key";
import { changeCurrentPassword } from "../../../lib/firebase/auth";
import { apiClient } from "../../../lib/http/api-client";
import { queryClient } from "../../../lib/query/query-client";

interface PasswordFields {
  password: string;
  confirmation: string;
}

export function ForcePasswordChangePage() {
  const navigate = useNavigate();
  const [error, setError] = useState<string>();
  const [submitting, setSubmitting] = useState(false);

  async function submit(values: PasswordFields) {
    setSubmitting(true);
    setError(undefined);
    try {
      await changeCurrentPassword(values.password);
      await apiClient.post("/users/me/password-changed");
      await queryClient.invalidateQueries({ queryKey: currentUserQueryRoot });
      navigate("/", { replace: true });
    } catch {
      setError("Không thể cập nhật mật khẩu. Hãy đăng nhập lại rồi thử tiếp.");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <main className="auth-shell">
      <section className="auth-panel">
        <Typography.Title level={2}>Hoàn tất thiết lập lần đầu</Typography.Title>
        <Typography.Paragraph type="secondary">
          Đây là bước bảo mật bắt buộc cho tài khoản CMS. Quyền truy cập vẫn được kiểm soát theo vai trò nhân sự.
        </Typography.Paragraph>
        {error && <Alert showIcon type="error" message={error} />}
        <Form<PasswordFields> className="auth-form" layout="vertical" onFinish={(values) => void submit(values)}>
          <Form.Item name="password" label="Mật khẩu mới" rules={[{ required: true, min: 8 }]}>
            <Input.Password autoComplete="new-password" />
          </Form.Item>
          <Form.Item
            name="confirmation"
            label="Xác nhận mật khẩu"
            dependencies={["password"]}
            rules={[
              { required: true },
              ({ getFieldValue }) => ({
                validator(_, value) {
                  return value === getFieldValue("password")
                    ? Promise.resolve()
                    : Promise.reject(new Error("Mật khẩu xác nhận không khớp."));
                }
              })
            ]}
          >
            <Input.Password autoComplete="new-password" />
          </Form.Item>
          <Button block htmlType="submit" loading={submitting} type="primary">
            Cập nhật mật khẩu
          </Button>
        </Form>
      </section>
    </main>
  );
}
