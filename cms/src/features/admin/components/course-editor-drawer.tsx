import { Alert, Button, Drawer, Form, Input, InputNumber, Select, Space, Switch } from "antd";
import { useEffect, useMemo } from "react";
import type { AdminUser, CourseDetail, CoursePayload } from "../api/admin-api";

const FACULTY_OPTIONS = [
  "Khoa Công nghệ Điện - Điện tử",
  "Khoa Tài chính Kế toán",
  "Khoa Công nghệ Cơ khí",
  "Khoa Du lịch và Ẩm thực",
  "Khoa Quản trị Kinh doanh",
  "Khoa Giáo dục thể chất và Quốc phòng An ninh",
  "Khoa Ngoại ngữ",
  "Khoa Công nghệ May và Thời trang",
  "Khoa Công nghệ Hoá học",
  "Khoa Khoa học ứng dụng",
  "Khoa Công nghệ Thông tin",
  "Khoa Sinh học và Môi trường",
  "Khoa Công nghệ Thực phẩm",
  "Khoa Luật",
  "Khoa Lý luận Chính trị",
  "Khoa Thương Mại",
  "Khoa Kinh tế và Quản lý Công nghiệp"
];

const SEMESTER_OPTIONS = ["HK1", "HK2", "HK3"];
const ACADEMIC_YEAR_OPTIONS = ["2026-2027"];

interface CourseEditorDrawerProps {
  open: boolean;
  course?: CourseDetail;
  lecturers: AdminUser[];
  lecturersUnavailable?: boolean;
  saving?: boolean;
  error?: string;
  onClose: () => void;
  onLecturerSearch?: (keyword: string) => void;
  onSave: (payload: CoursePayload) => void;
}

export function CourseEditorDrawer({
  open,
  course,
  lecturers,
  lecturersUnavailable = false,
  saving = false,
  error,
  onClose,
  onLecturerSearch,
  onSave
}: CourseEditorDrawerProps) {
  const [form] = Form.useForm<CoursePayload>();
  const selectedFaculty = Form.useWatch("faculty", form);
  const semesterOptions = useMemo(
    () => Array.from(new Set([course?.semester, ...SEMESTER_OPTIONS].filter((value): value is string => Boolean(value)))),
    [course?.semester]
  );
  const academicYearOptions = useMemo(
    () => Array.from(new Set([course?.academicYear, ...ACADEMIC_YEAR_OPTIONS].filter((value): value is string => Boolean(value)))),
    [course?.academicYear]
  );
  const facultyLecturers = useMemo(
    () => lecturers.filter((lecturer) => lecturer.faculty === selectedFaculty),
    [lecturers, selectedFaculty]
  );

  useEffect(() => {
    if (!open) return;
    form.setFieldsValue({
      name: course?.name,
      code: course?.code,
      semester: course?.semester ?? "HK1",
      academicYear: course?.academicYear ?? "2026-2027",
      faculty: course?.faculty,
      minGroupSize: course?.minGroupSize ?? 2,
      maxGroupSize: course?.maxGroupSize ?? 5,
      allowCustomTopic: course?.allowCustomTopic ?? true,
      lecturerIds: course?.lecturerIds ?? []
    });
  }, [course, form, open]);

  return (
    <Drawer
      title={course ? "Sửa môn học" : "Tạo môn học"}
      open={open}
      onClose={onClose}
      width={520}
      destroyOnHidden
    >
      <Form
        form={form}
        layout="vertical"
        onFinish={(values) => {
          const selected = values.lecturerIds?.[0];
          const original = course?.lecturerIds?.[0];
          onSave({
            ...values,
            lecturerIds: course && selected === original
              ? undefined
              : selected ? [selected] : []
          });
        }}
      >
        {error && <Alert showIcon type="error" message="Không thể lưu môn học" description={error} style={{ marginBottom: 16 }} />}
        <Form.Item label="Mã môn học" name="code" rules={[{ required: true, message: "Mã môn học là bắt buộc" }]}>
          <Input disabled={Boolean(course)} />
        </Form.Item>
        <Form.Item label="Tên môn học" name="name" rules={[{ required: true, message: "Tên môn học là bắt buộc" }]}>
          <Input />
        </Form.Item>
        <Space.Compact block>
          <Form.Item label="Học kỳ" name="semester" rules={[{ required: true }]} style={{ width: "50%" }}>
            <Select options={semesterOptions.map((value) => ({ label: value, value }))} />
          </Form.Item>
          <Form.Item label="Năm học" name="academicYear" rules={[{ required: true }]} style={{ width: "50%" }}>
            <Select options={academicYearOptions.map((value) => ({ label: value, value }))} />
          </Form.Item>
        </Space.Compact>
        <Form.Item label="Khoa" name="faculty" rules={[{ required: true }]}>
          <Select
            showSearch
            allowClear
            placeholder="Chọn khoa"
            optionFilterProp="label"
            options={FACULTY_OPTIONS.map((value) => ({ label: value, value }))}
            onChange={() => {
              form.setFieldValue("lecturerIds", []);
              onLecturerSearch?.("");
            }}
          />
        </Form.Item>
        <Space.Compact block>
          <Form.Item label="Số thành viên tối thiểu" name="minGroupSize" style={{ width: "50%" }}>
            <InputNumber min={1} style={{ width: "100%" }} />
          </Form.Item>
          <Form.Item label="Số thành viên tối đa" name="maxGroupSize" style={{ width: "50%" }}>
            <InputNumber min={1} style={{ width: "100%" }} />
          </Form.Item>
        </Space.Compact>
        {lecturersUnavailable && (
          <Alert
            type="error"
            message="Không thể tải danh sách giảng viên"
            description="Chưa thể thay đổi phân công cho đến khi tải được danh sách giảng viên."
            style={{ marginBottom: 16 }}
          />
        )}
        <Form.Item label="Giảng viên phụ trách" name="lecturerIds">
          <Select
            mode="multiple"
            maxCount={1}
            allowClear
            showSearch
            disabled={lecturersUnavailable || !selectedFaculty}
            filterOption={false}
            notFoundContent={selectedFaculty ? "Chưa có giảng viên phù hợp" : "Chọn khoa trước"}
            placeholder={selectedFaculty ? "Tìm và chọn một giảng viên" : "Chọn khoa trước"}
            onSearch={(keyword) => onLecturerSearch?.(keyword)}
            options={facultyLecturers.map((lecturer) => ({
              label: lecturer.displayName ?? lecturer.email,
              value: lecturer.id
            }))}
          />
        </Form.Item>
        <Form.Item label="Cho phép sinh viên tự đề xuất đề tài" name="allowCustomTopic" valuePropName="checked">
          <Switch />
        </Form.Item>
        <Space>
          <Button type="primary" htmlType="submit" loading={saving}>Lưu môn học</Button>
          <Button onClick={onClose}>Hủy</Button>
        </Space>
      </Form>
    </Drawer>
  );
}
