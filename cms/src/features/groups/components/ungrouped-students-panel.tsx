import { Card, List, Pagination, Tag, Typography } from "antd";
import type { UngroupedStudent } from "../api/group-oversight-api";

interface Props {
  students: UngroupedStudent[];
  loading: boolean;
  page: number;
  total: number;
  onPageChange: (page: number) => void;
}

export function UngroupedStudentsPanel({ students, loading, page, total, onPageChange }: Props) {
  return (
    <Card className="metric-card" title={`Sinh viên chưa có nhóm (${total})`}>
      <List loading={loading} dataSource={students} locale={{ emptyText: "Tất cả sinh viên đã có nhóm" }}
        renderItem={(student) => (
          <List.Item extra={<Tag color={student.active ? "success" : "default"}>{student.active ? "Đang hoạt động" : "Chỉ có trong danh sách lớp"}</Tag>}>
            <Typography.Text>{student.mssv} - {student.displayName}</Typography.Text>
          </List.Item>
        )} />
      {total > 10 && <Pagination current={page + 1} pageSize={10} total={total}
        onChange={(nextPage) => onPageChange(nextPage - 1)} />}
    </Card>
  );
}
