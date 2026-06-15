import { Alert, Button, Input, InputNumber, Modal, Select, Space, Table, Typography, Upload, type UploadFile } from "antd";
import { useEffect, useState } from "react";
import type { TopicImportPreview, TopicImportResult, TopicImportRow } from "../api/topic-api";

interface TopicExcelUploadModalProps {
  open: boolean;
  uploading?: boolean;
  previewing?: boolean;
  downloading?: boolean;
  onCancel: () => void;
  onDownloadTemplate: () => Promise<unknown>;
  onPreview?: (file: File) => Promise<TopicImportPreview>;
  onImportRows?: (rows: TopicImportRow[]) => Promise<TopicImportResult>;
  onUpload: (file: File) => Promise<TopicImportResult>;
}

const templateColumns = [
  { title: "Tên đề tài", dataIndex: "title" },
  { title: "Mô tả", dataIndex: "description" },
  { title: "Công nghệ", dataIndex: "technologies" },
  { title: "Độ khó", dataIndex: "difficulty" },
  { title: "Số nhóm tối đa", dataIndex: "maxGroups" }
];

const templateRows = [{
  key: "sample",
  title: "Ứng dụng quản lý đồ án",
  description: "Mô tả mục tiêu, phạm vi và sản phẩm cần nộp",
  technologies: "React, Spring Boot, PostgreSQL",
  difficulty: "medium",
  maxGroups: 3
}];

export function TopicExcelUploadModal({
  open,
  uploading = false,
  previewing = false,
  downloading = false,
  onCancel,
  onDownloadTemplate,
  onPreview,
  onImportRows,
  onUpload
}: TopicExcelUploadModalProps) {
  const [file, setFile] = useState<UploadFile>();
  const [rows, setRows] = useState<TopicImportRow[]>([]);
  const [previewErrors, setPreviewErrors] = useState<string[]>([]);
  const [result, setResult] = useState<TopicImportResult>();
  const [error, setError] = useState<string>();
  const requiresPreview = Boolean(onPreview && onImportRows);

  useEffect(() => {
    if (!open) {
      setFile(undefined);
      setRows([]);
      setPreviewErrors([]);
      setResult(undefined);
      setError(undefined);
    }
  }, [open]);

  async function submit() {
    if (rows.length === 0 && !file?.originFileObj) return;
    if (requiresPreview && rows.length === 0) {
      setError("Chưa đọc được dữ liệu từ file. Vui lòng kiểm tra backend preview và thử lại.");
      return;
    }
    setError(undefined);
    try {
      setResult(rows.length > 0 ? await onImportRows!(rows) : await onUpload(file!.originFileObj!));
    } catch {
      setResult(undefined);
      setError("Upload đề tài thất bại. Kiểm tra file Excel và thử lại.");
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

  function updateRow(index: number, patch: Partial<TopicImportRow>) {
    setRows((current) => current.map((row, rowIndex) => rowIndex === index ? { ...row, ...patch } : row));
  }

  return (
    <Modal title="Upload đề tài bằng Excel" open={open} onCancel={onCancel} footer={null} width={760} destroyOnHidden>
      <Space direction="vertical" size={16} style={{ width: "100%" }}>
        <Alert
          showIcon
          type="info"
          message="File mẫu"
          description="Điền đúng các cột bên dưới. Độ khó dùng easy, medium hoặc hard; có thể nhập Dễ, Trung bình, Khó."
        />
        <Table
          size="small"
          pagination={false}
          columns={templateColumns}
          dataSource={templateRows}
          scroll={{ x: 720 }}
        />
        <Button loading={downloading} onClick={() => void onDownloadTemplate()}>
          Tải file mẫu
        </Button>
        <Typography.Text strong>File đề tài</Typography.Text>
        <Upload
          maxCount={1}
          accept=".xlsx,.xls"
          beforeUpload={() => false}
          fileList={file ? [file] : []}
          onChange={({ fileList }) => {
            const nextFile = fileList.at(-1);
            setFile(nextFile);
            setRows([]);
            setPreviewErrors([]);
            setResult(undefined);
            void preview(nextFile);
          }}
        >
          <Button>Chọn file Excel</Button>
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
            scroll={{ x: 980, y: 300 }}
            columns={[
              {
                title: "Tên đề tài",
                render: (_, row, index) => <Input value={row.title} onChange={(event) => updateRow(index, { title: event.target.value })} />
              },
              {
                title: "Mô tả",
                render: (_, row, index) => <Input value={row.description} onChange={(event) => updateRow(index, { description: event.target.value })} />
              },
              {
                title: "Công nghệ",
                render: (_, row, index) => <Input value={row.technologies} onChange={(event) => updateRow(index, { technologies: event.target.value })} />
              },
              {
                title: "Độ khó",
                render: (_, row, index) => <Select style={{ width: 120 }} value={row.difficulty} onChange={(difficulty) => updateRow(index, { difficulty })}
                  options={[
                    { value: "easy", label: "Dễ" },
                    { value: "medium", label: "Trung bình" },
                    { value: "hard", label: "Khó" }
                  ]} />
              },
              {
                title: "Số nhóm",
                render: (_, row, index) => <InputNumber min={1} value={row.maxGroups} onChange={(maxGroups) => updateRow(index, { maxGroups: Number(maxGroups ?? 1) })} />
              },
              {
                title: "",
                render: (_, _row, index) => <Button danger onClick={() => setRows((current) => current.filter((__, rowIndex) => rowIndex !== index))}>Xóa</Button>
              }
            ]}
          />
        )}
        <Button type="primary" loading={uploading || previewing} disabled={(!file && rows.length === 0) || (requiresPreview && rows.length === 0)} onClick={() => void submit()}>
          Xác nhận tạo đề tài
        </Button>
        {error && <Alert showIcon type="error" message="Upload thất bại" description={error} />}
        {result && (
          <Alert
            showIcon
            type={result.failedCount > 0 ? "warning" : "success"}
            message={result.failedCount > 0
              ? "Chưa tạo đề tài vì file có dòng không hợp lệ"
              : `Đã tạo ${result.successCount} đề tài`}
            description={result.failedRows.join("\n") || "Upload đề tài thành công"}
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
