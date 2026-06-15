import { Alert, Button, Card, Flex, Popconfirm, Space, Table, Tag, Typography } from "antd";
import type { ColumnsType } from "antd/es/table";
import { useRef, useState } from "react";
import { Link } from "react-router-dom";
import { CourseEditorDrawer } from "../components/course-editor-drawer";
import { StudentRosterUploadModal } from "../components/student-roster-upload-modal";
import type { CourseDetail, CoursePayload, CourseSummary } from "../api/admin-api";
import {
  useArchiveCourseMutation,
  useCourseDetailMutation,
  useCoursesQuery,
  useHardDeleteCourseMutation,
  useLecturersQuery,
  useRosterImportRowsMutation,
  useRosterPreviewMutation,
  useRosterUploadMutation,
  useSaveCourseMutation
} from "../api/use-admin-queries";

export function CourseManagementPage() {
  const [editorOpen, setEditorOpen] = useState(false);
  const [rosterOpen, setRosterOpen] = useState(false);
  const [editing, setEditing] = useState<CourseDetail>();
  const [error, setError] = useState<string>();
  const [saveError, setSaveError] = useState<string>();
  const [lecturerSearch, setLecturerSearch] = useState("");
  const courses = useCoursesQuery();
  const lecturers = useLecturersQuery(lecturerSearch);
  const saveCourse = useSaveCourseMutation();
  const archiveCourse = useArchiveCourseMutation();
  const hardDeleteCourse = useHardDeleteCourseMutation();
  const uploadRoster = useRosterUploadMutation();
  const previewRoster = useRosterPreviewMutation();
  const importRosterRows = useRosterImportRowsMutation();
  const loadCourse = useCourseDetailMutation();
  const editorRequest = useRef(0);

  function edit(course: CourseSummary) {
    const request = ++editorRequest.current;
    setError(undefined);
    setSaveError(undefined);
    loadCourse.mutate(course.id, {
      onSuccess: (detail) => {
        if (request !== editorRequest.current) return;
        setLecturerSearch("");
        setEditing(detail);
        setEditorOpen(true);
      },
      onError: () => {
        if (request === editorRequest.current) setError("Không thể tải chi tiết khóa học để chỉnh sửa.");
      }
    });
  }

  function courseActionPending(courseId: string) {
    return (archiveCourse.isPending && archiveCourse.variables === courseId)
      || (hardDeleteCourse.isPending && hardDeleteCourse.variables === courseId);
  }

  const columns: ColumnsType<CourseSummary> = [
    { title: "Mã", dataIndex: "code" },
    { title: "Tên khóa học", dataIndex: "name" },
    { title: "Học kỳ", render: (_, course) => `${course.semester} ${course.academicYear}` },
    { title: "Giảng viên", dataIndex: "lecturerCount" },
    {
      title: "Đề tài tự đề xuất",
      dataIndex: "allowCustomTopic",
      render: (allowed: boolean) => <Tag color={allowed ? "cyan" : "default"}>{allowed ? "Cho phép" : "Tắt"}</Tag>
    },
    {
      title: "Thao tác",
      render: (_, course) => (
        <Space wrap>
          <Link className="cms-action-link" to={`/admin/courses/${course.id}/topics`}>Đề tài</Link>
          <Link className="cms-action-link" to={`/admin/courses/${course.id}/groups`}>Nhóm</Link>
          <Button loading={loadCourse.isPending} onClick={() => edit(course)}>Sửa</Button>
          <Popconfirm
            title="Kết thúc môn học này?"
            description="Môn học sẽ chuyển sang trạng thái lưu trữ và không còn là môn học đang hoạt động."
            okText="Xác nhận"
            cancelText="Hủy"
            onConfirm={() => archiveCourse.mutate(course.id)}
          >
            <Button
              disabled={course.status === "archived" || hardDeleteCourse.isPending}
              loading={archiveCourse.isPending && archiveCourse.variables === course.id}
            >
              Kết thúc
            </Button>
          </Popconfirm>
          <Popconfirm
            title="Xóa vĩnh viễn môn học này?"
            description="Hành động này xóa khỏi cơ sở dữ liệu và không thể hoàn tác."
            okText="Xóa vĩnh viễn"
            cancelText="Hủy"
            okButtonProps={{ danger: true }}
            onConfirm={() => hardDeleteCourse.mutate(course.id)}
          >
            <Button danger disabled={archiveCourse.isPending} loading={courseActionPending(course.id)}>
              Xóa vĩnh viễn
            </Button>
          </Popconfirm>
        </Space>
      )
    }
  ];

  function save(payload: CoursePayload) {
    setSaveError(undefined);
    saveCourse.mutate({ id: editing?.id, payload }, {
      onSuccess: () => {
        editorRequest.current++;
        setEditorOpen(false);
        setEditing(undefined);
        setLecturerSearch("");
      },
      onError: () => setSaveError("Không thể lưu khóa học. Kiểm tra dữ liệu và thử lại.")
    });
  }

  return (
    <>
      <Flex justify="space-between" align="center" className="page-header">
        <div>
          <Typography.Title level={2}>Môn học</Typography.Title>
          <Typography.Text type="secondary">Thiết lập học phần, giảng viên, đề tài và nhóm sinh viên.</Typography.Text>
        </div>
        <Space wrap className="page-header-actions">
          <Button onClick={() => setRosterOpen(true)}>Tải danh sách lớp</Button>
          <Button type="primary" onClick={() => {
            editorRequest.current++;
            setEditing(undefined);
            setSaveError(undefined);
            setLecturerSearch("");
            setEditorOpen(true);
          }}>
            Tạo môn học
          </Button>
        </Space>
      </Flex>

      <Card className="metric-card">
        {error && <Alert type="error" message={error} style={{ marginBottom: 16 }} />}
        {courses.isError && <Alert showIcon type="error" message="Không thể tải danh sách khóa học" style={{ marginBottom: 16 }} />}
        {archiveCourse.isError && <Alert showIcon type="error" message="Không thể kết thúc môn học" style={{ marginBottom: 16 }} />}
        {hardDeleteCourse.isError && <Alert showIcon type="error" message="Không thể xóa vĩnh viễn môn học" style={{ marginBottom: 16 }} />}
        <Table
          rowKey="id"
          loading={courses.isLoading}
          columns={columns}
          dataSource={courses.data?.items ?? []}
          pagination={{ pageSize: 8 }}
          scroll={{ x: 960 }}
        />
      </Card>

      <CourseEditorDrawer
        open={editorOpen}
        course={editing}
        lecturers={lecturers.data?.items ?? []}
        lecturersUnavailable={lecturers.isError}
        onLecturerSearch={setLecturerSearch}
        saving={saveCourse.isPending}
        error={saveError}
        onClose={() => {
          editorRequest.current++;
          setEditorOpen(false);
          setSaveError(undefined);
          setLecturerSearch("");
        }}
        onSave={save}
      />
      <StudentRosterUploadModal
        open={rosterOpen}
        courses={courses.data?.items ?? []}
        uploading={uploadRoster.isPending || importRosterRows.isPending}
        previewing={previewRoster.isPending}
        onClose={() => setRosterOpen(false)}
        onPreview={(file) => previewRoster.mutateAsync(file)}
        onImportRows={(courseId, rows, mode) => importRosterRows.mutateAsync({ courseId, rows, mode })}
        onUpload={(courseId, file, mode) => uploadRoster.mutateAsync({ courseId, file, mode })}
      />
    </>
  );
}
