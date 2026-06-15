import { Button, Popconfirm, Table, Tag } from "antd";
import type { ColumnsType } from "antd/es/table";
import type { AdminUser } from "../api/admin-api";

interface UserActivationTableProps {
  users: AdminUser[];
  loading?: boolean;
  pendingUid?: string;
  onSetActive: (uid: string, active: boolean) => void;
}

export function UserActivationTable({ users, loading = false, pendingUid, onSetActive }: UserActivationTableProps) {
  const columns: ColumnsType<AdminUser> = [
    { title: "Họ tên", dataIndex: "displayName", render: (value, user) => value || user.email },
    { title: "Email", dataIndex: "email" },
    { title: "Khoa", dataIndex: "faculty" },
    {
      title: "Trạng thái",
      dataIndex: "isActive",
      render: (active: boolean) => <Tag color={active ? "success" : "error"}>{active ? "Đang hoạt động" : "Đã khóa"}</Tag>
    },
    {
      title: "Thao tác",
      render: (_, user) => (
        <Popconfirm
          title={`${user.isActive ? "Khóa" : "Mở khóa"} tài khoản này?`}
          description={user.isActive ? "Người dùng sẽ mất quyền truy cập CMS và API." : "Người dùng sẽ được khôi phục quyền truy cập."}
          okText="Xác nhận"
          cancelText="Hủy"
          onConfirm={() => onSetActive(user.id, !user.isActive)}
        >
          <Button loading={pendingUid === user.id} disabled={Boolean(pendingUid)}>
            {user.isActive ? "Khóa" : "Mở khóa"}
          </Button>
        </Popconfirm>
      )
    }
  ];

  return <Table rowKey="id" loading={loading} columns={columns} dataSource={users} pagination={{ pageSize: 8 }} scroll={{ x: 760 }} />;
}
