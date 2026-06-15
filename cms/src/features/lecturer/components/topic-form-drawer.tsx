import { Alert, Button, Drawer, Form, Input, InputNumber, Select, Space } from "antd";
import { useEffect, useState } from "react";
import type { TopicDetail, TopicPayload } from "../api/topic-api";

interface Props {
  open: boolean;
  topic?: TopicDetail;
  pending?: boolean;
  onClose: () => void;
  onSave: (payload: TopicPayload) => Promise<unknown> | void;
}

export function TopicFormDrawer({ open, topic, pending, onClose, onSave }: Props) {
  const [form] = Form.useForm();
  const [failure, setFailure] = useState(false);

  useEffect(() => {
    setFailure(false);
    if (!open) {
      form.resetFields();
      return;
    }
    form.setFieldsValue({
      title: topic?.title,
      description: topic?.description,
      technologies: topic?.technologies?.join(", "),
      difficulty: topic?.difficulty ?? "medium",
      maxGroups: topic?.maxGroups ?? 1
    });
  }, [form, open, topic]);

  async function submit() {
    try {
      const value = await form.validateFields();
      await onSave({
        ...value,
        technologies: value.technologies?.split(",").map((entry: string) => entry.trim()).filter(Boolean)
      });
    } catch (error) {
      if (!(error && typeof error === "object" && "errorFields" in error)) setFailure(true);
    }
  }

  return (
    <Drawer title={topic ? "Sửa đề tài" : "Tạo đề tài"} open={open} width={560} onClose={onClose}>
      <Space direction="vertical" size={16} style={{ width: "100%" }}>
        {failure && <Alert type="error" message="Không thể lưu đề tài" showIcon />}
        <Form form={form} layout="vertical">
          <Form.Item label="Tên đề tài" name="title" rules={[{ required: true, message: "Tên đề tài là bắt buộc" }]}>
            <Input />
          </Form.Item>
          <Form.Item label="Mô tả" name="description"><Input.TextArea rows={4} /></Form.Item>
          <Form.Item label="Công nghệ" name="technologies"><Input placeholder="React, Firebase" /></Form.Item>
          <Form.Item label="Độ khó" name="difficulty" initialValue="medium">
            <Select options={[
              { value: "easy", label: "Dễ" },
              { value: "medium", label: "Trung bình" },
              { value: "hard", label: "Khó" }
            ]} />
          </Form.Item>
          <Form.Item label="Số nhóm tối đa" name="maxGroups" initialValue={1}>
            <InputNumber min={1} style={{ width: "100%" }} />
          </Form.Item>
        </Form>
        <Button type="primary" loading={pending} onClick={() => void submit()}>Lưu đề tài</Button>
      </Space>
    </Drawer>
  );
}
