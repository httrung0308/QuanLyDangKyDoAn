import { LockOutlined, MailOutlined } from "@ant-design/icons";
import { Alert, Button, Form, Input, Typography } from "antd";
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { FirebaseConfigurationError, loginWithEmail } from "../../../lib/firebase/auth";

interface LoginFields {
  email: string;
  password: string;
}

export function LoginPage() {
  const navigate = useNavigate();
  const [error, setError] = useState<string>();
  const [submitting, setSubmitting] = useState(false);

  async function submit(values: LoginFields) {
    setSubmitting(true);
    setError(undefined);
    try {
      await loginWithEmail(values.email, values.password);
      navigate("/", { replace: true });
    } catch (error) {
      setError(error instanceof FirebaseConfigurationError ? error.message : "Email hoặc mật khẩu không chính xác.");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <>
      <div className="auth-copy">
        <Typography.Title level={2}>Đăng nhập CMS</Typography.Title>
        <Typography.Text type="secondary">Dành cho quản trị viên và giảng viên.</Typography.Text>
      </div>
      {error && <Alert showIcon type="error" message={error} />}
      <Form<LoginFields> className="auth-form" layout="vertical" onFinish={(values) => void submit(values)}>
        <Form.Item name="email" label="Email" rules={[{ required: true }, { type: "email" }]}>
          <Input autoComplete="email" prefix={<MailOutlined aria-hidden="true" />} />
        </Form.Item>
        <Form.Item name="password" label="Mật khẩu" rules={[{ required: true }]}>
          <Input.Password autoComplete="current-password" prefix={<LockOutlined aria-hidden="true" />} />
        </Form.Item>
        <Button block htmlType="submit" loading={submitting} type="primary">
          Đăng nhập
        </Button>
      </Form>
    </>
  );
}
