import { Descriptions, Drawer, List, Spin, Tag, Typography } from "antd";
import type { GroupAuditDetail } from "../api/group-oversight-api";

interface Props {
  open: boolean;
  loading: boolean;
  group?: GroupAuditDetail;
  onClose: () => void;
}

export function GroupAuditDrawer({ open, loading, group, onClose }: Props) {
  const statusLabels: Record<string, string> = {
    forming: "Đang lập nhóm",
    registered: "Đã đăng ký",
    approved: "Đã duyệt",
    pending: "Chờ duyệt",
    rejected: "Từ chối"
  };
  const roleLabels: Record<string, string> = {
    leader: "Nhóm trưởng",
    member: "Thành viên"
  };
  return (
    <Drawer title={group?.name ?? "Lịch sử nhóm"} width={560} open={open} onClose={onClose}>
      {loading && <Spin />}
      {group && <>
        <Descriptions column={1} size="small">
          <Descriptions.Item label="Nhóm trưởng">{group.leaderDisplayName ?? "Chưa có"}</Descriptions.Item>
          <Descriptions.Item label="Trạng thái"><Tag color="blue">{statusLabels[group.status] ?? group.status}</Tag></Descriptions.Item>
        </Descriptions>
        <Typography.Title level={5}>Thành viên</Typography.Title>
        <List dataSource={group.members} renderItem={(member) => (
          <List.Item extra={<Tag>{roleLabels[member.role] ?? member.role}</Tag>}>
            {member.mssv ?? "Chưa có mã"} - {member.displayName ?? member.userId}
          </List.Item>
        )} />
        <Typography.Title level={5}>Lịch sử đăng ký đề tài</Typography.Title>
        <List dataSource={group.registrationHistory} locale={{ emptyText: "Chưa có lịch sử đăng ký đề tài" }}
          renderItem={(registration) => (
            <List.Item extra={<Tag>{statusLabels[registration.status] ?? registration.status}</Tag>}>
              {registration.topicTitle ?? "Không rõ đề tài"}
            </List.Item>
          )} />
      </>}
    </Drawer>
  );
}
