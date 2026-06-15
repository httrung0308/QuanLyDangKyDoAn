import { Button, Table, Tag } from "antd";
import type { ColumnsType } from "antd/es/table";
import { Link } from "react-router-dom";
import type { GroupAuditRow } from "../api/group-oversight-api";

interface Props {
  rows: GroupAuditRow[];
  loading: boolean;
  page: number;
  total: number;
  topicWorkspacePath: string;
  onPageChange: (page: number) => void;
  onInspect: (groupId: string) => void;
}

export function GroupMatrixTable({
  rows, loading, page, total, topicWorkspacePath, onPageChange, onInspect
}: Props) {
  const statusLabels: Record<string, string> = {
    forming: "Đang lập nhóm",
    registered: "Đã đăng ký",
    approved: "Đã duyệt",
    pending: "Chờ duyệt",
    rejected: "Từ chối"
  };
  const columns: ColumnsType<GroupAuditRow> = [
    { title: "Nhóm", dataIndex: "name" },
    { title: "Nhóm trưởng", render: (_, row) => row.leaderDisplayName ?? "-" },
    { title: "Thành viên", dataIndex: "memberCount" },
    { title: "Trạng thái", render: (_, row) => <Tag color={row.status === "registered" ? "success" : "cyan"}>{statusLabels[row.status] ?? row.status}</Tag> },
    { title: "Đề tài đã gắn", render: (_, row) => row.topicTitle ?? "Chưa đăng ký" },
    {
      title: "Trạng thái đăng ký",
      render: (_, row) => row.registrationStatus
        ? <Tag color={row.registrationStatus === "approved" ? "success" : "warning"}>{statusLabels[row.registrationStatus] ?? row.registrationStatus}</Tag>
        : "-"
    },
    {
      title: "Thao tác",
      render: (_, row) => (
        <span className="responsive-actions">
          <Button type="link" onClick={() => onInspect(row.id)}>Xem lịch sử</Button>
          {row.registrationStatus === "pending" && row.topicId &&
            <Link to={`${topicWorkspacePath}?reviewTopic=${row.topicId}`}>Duyệt đề xuất</Link>}
        </span>
      )
    }
  ];

  return <Table rowKey="id" loading={loading} columns={columns} dataSource={rows}
    pagination={{ current: page + 1, pageSize: 10, total }}
    scroll={{ x: 980 }}
    onChange={(pagination) => onPageChange((pagination.current ?? 1) - 1)} />;
}
