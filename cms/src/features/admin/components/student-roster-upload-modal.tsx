import { Alert, Button, Checkbox, Input, Modal, Radio, Select, Space, Table, Typography, Upload, type UploadFile } from "antd";
import { useEffect, useState } from "react";
import type { CourseSummary, RosterUploadMode, RosterUploadResult, StudentRosterPreview, StudentRosterRow } from "../api/admin-api";

interface StudentRosterUploadModalProps {
  open: boolean;
  courses: CourseSummary[];
  uploading?: boolean;
  previewing?: boolean;
  onClose: () => void;
  onPreview?: (file: File) => Promise<StudentRosterPreview>;
  onImportRows?: (courseId: string, rows: StudentRosterRow[], mode: RosterUploadMode) => Promise<RosterUploadResult>;
  onUpload: (courseId: string, file: File, mode: RosterUploadMode) => Promise<RosterUploadResult>;
}

export function StudentRosterUploadModal({
  open,
  courses,
  uploading = false,
  previewing = false,
  onClose,
  onPreview,
  onImportRows,
  onUpload
}: StudentRosterUploadModalProps) {
  const [courseId, setCourseId] = useState<string>();
  const [file, setFile] = useState<UploadFile>();
  const [rows, setRows] = useState<StudentRosterRow[]>([]);
  const [previewErrors, setPreviewErrors] = useState<string[]>([]);
  const [mode, setMode] = useState<RosterUploadMode>("append");
  const [confirmed, setConfirmed] = useState(false);
  const [result, setResult] = useState<RosterUploadResult>();
  const [error, setError] = useState<string>();
  const requiresPreview = Boolean(onPreview && onImportRows);

  useEffect(() => {
    if (!open) {
      setCourseId(undefined);
      setFile(undefined);
      setRows([]);
      setPreviewErrors([]);
      setMode("append");
      setConfirmed(false);
      setResult(undefined);
      setError(undefined);
    }
  }, [open]);

  async function submit() {
    if (!courseId) return;
    if (rows.length === 0 && !file?.originFileObj) return;
    if (requiresPreview && rows.length === 0) {
      setError("Chưa đọc được dữ liệu từ file. Vui lòng kiểm tra backend preview và thử lại.");
      return;
    }
    setError(undefined);
    try {
      setResult(rows.length > 0
        ? await onImportRows!(courseId, rows, mode)
        : await onUpload(courseId, file!.originFileObj!, mode));
    } catch {
      setResult(undefined);
      setError("Tải danh sách lớp thất bại. Kiểm tra file XLSX và thử lại.");
    }
  }

  async function preview(nextFile?: UploadFile) {
    if (!nextFile?.originFileObj) return;
    if (!onPreview) return;
    setError(undefined);
    setResult(undefined);
    try {
      const preview = await onPreview(nextFile.originFileObj);
      setRows(preview.rows);
      setPreviewErrors(preview.failedRows);
    } catch (previewError) {
      setRows([]);
      setPreviewErrors([]);
      setError(isMissingPreviewEndpoint(previewError)
        ? "Backend đang chạy chưa có endpoint đọc trước file. Hãy chạy lại backend từ thư mục dự án hiện tại rồi thử lại."
        : "Không thể đọc file Excel. Kiểm tra định dạng và thử lại.");
    }
  }

  function updateRow(index: number, patch: Partial<StudentRosterRow>) {
    setRows((current) => current.map((row, rowIndex) => rowIndex === index ? { ...row, ...patch } : row));
  }

  return (
    <Modal title="Tải danh sách sinh viên" open={open} onCancel={onClose} footer={null} destroyOnHidden>
      <Space direction="vertical" size={16} style={{ width: "100%" }}>
        <Typography.Text strong>Môn học</Typography.Text>
        <Select
          aria-label="Môn học"
          placeholder="Chọn môn học"
          value={courseId}
          onChange={setCourseId}
          style={{ width: "100%" }}
          options={courses.map((course) => ({ label: `${course.code} · ${course.name}`, value: course.id }))}
        />
        <Upload
          maxCount={1}
          accept=".xlsx"
          beforeUpload={() => false}
          fileList={file ? [file] : []}
          onChange={({ fileList }) => {
            const nextFile = fileList.at(-1);
            setFile(nextFile);
            setRows([]);
            setPreviewErrors([]);
            void preview(nextFile);
          }}
        >
          <Button>Chọn file XLSX</Button>
        </Upload>
        {previewErrors.length > 0 && (
          <Alert showIcon type="warning" message="Có dòng cần kiểm tra" description={previewErrors.join("\n")} />
        )}
        {rows.length > 0 && (
          <Table
            size="small"
            rowKey="previewKey"
            pagination={false}
            dataSource={rows.map((row, index) => ({ ...row, previewKey: String(index) }))}
            scroll={{ x: 760, y: 260 }}
            columns={[
              {
                title: "MSSV",
                render: (_, row, index) => <Input value={row.mssv} onChange={(event) => updateRow(index, { mssv: event.target.value })} />
              },
              {
                title: "Họ tên",
                render: (_, row, index) => <Input value={row.fullName} onChange={(event) => updateRow(index, { fullName: event.target.value })} />
              },
              {
                title: "Lớp",
                render: (_, row, index) => <Input value={row.className} onChange={(event) => updateRow(index, { className: event.target.value })} />
              },
              {
                title: "",
                render: (_, _row, index) => <Button danger onClick={() => setRows((current) => current.filter((__, rowIndex) => rowIndex !== index))}>Xóa</Button>
              }
            ]}
          />
        )}
        <Radio.Group
          value={mode}
          onChange={(event) => {
            setMode(event.target.value);
            setConfirmed(false);
            setResult(undefined);
          }}
        >
          <Space direction="vertical">
            <Radio value="append">Thêm/cập nhật sinh viên, giữ nguyên danh sách hiện có</Radio>
            <Radio value="replace">Thay thế toàn bộ danh sách hiện tại</Radio>
          </Space>
        </Radio.Group>
        <Alert
          type={mode === "replace" ? "warning" : "info"}
          showIcon
          message={mode === "replace"
            ? "Danh sách tải lên sẽ thay thế danh sách hiện tại"
            : "Danh sách tải lên sẽ được thêm vào môn học"}
          description={mode === "replace"
            ? "Sinh viên không có trong file mới sẽ bị gỡ khỏi danh sách môn học. Nếu có dòng không hợp lệ, hệ thống sẽ không thay thế danh sách."
            : "Sinh viên đang học trong môn vẫn được giữ lại. File chỉ thêm hoặc cập nhật hồ sơ sinh viên theo MSSV."}
        />
        {mode === "replace" && (
          <Checkbox checked={confirmed} onChange={(event) => setConfirmed(event.target.checked)}>
            Tôi hiểu thao tác này sẽ thay thế danh sách hiện tại.
          </Checkbox>
        )}
        <Button type="primary" loading={uploading || previewing} disabled={!courseId || (!file && rows.length === 0) || (requiresPreview && rows.length === 0) || (mode === "replace" && !confirmed)} onClick={() => void submit()}>
          {mode === "replace" ? "Xác nhận thay thế" : "Xác nhận thêm vào danh sách"}
        </Button>
        {error && <Alert showIcon type="error" message="Tải danh sách thất bại" description={error} />}
        {result && (
          <Alert
            type={result.failedCount > 0 ? "warning" : "success"}
            message={result.failedCount > 0
              ? "Chưa cập nhật danh sách vì có dòng không hợp lệ"
              : `Đã nhập ${result.successCount} sinh viên`}
            description={result.failedRows.join("\n") || (mode === "replace"
              ? "Đã thay thế danh sách thành công"
              : "Đã thêm/cập nhật danh sách thành công")}
          />
        )}
      </Space>
    </Modal>
  );
}

function isMissingPreviewEndpoint(error: unknown) {
  return typeof error === "object"
    && error !== null
    && "response" in error
    && (error as { response?: { status?: number } }).response?.status === 404;
}
