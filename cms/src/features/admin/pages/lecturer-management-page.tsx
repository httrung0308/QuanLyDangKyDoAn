import { Alert, Button, Card, Flex, Tabs, Typography } from "antd";
import { useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { CreateLecturerModal } from "../components/create-lecturer-modal";
import { UserActivationTable } from "../components/user-activation-table";
import { createLecturer, type LecturerPayload } from "../api/admin-api";
import {
  adminKeys,
  useLecturersQuery,
  useSetUserActiveMutation,
  useStudentsQuery
} from "../api/use-admin-queries";

export function LecturerManagementPage() {
  const [createOpen, setCreateOpen] = useState(false);
  const lecturers = useLecturersQuery();
  const students = useStudentsQuery();
  const setActive = useSetUserActiveMutation();
  const queryClient = useQueryClient();
  const [creating, setCreating] = useState(false);

  async function create(payload: LecturerPayload) {
    setCreating(true);
    try {
      const secret = await createLecturer(payload);
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: adminKeys.lecturers() }),
        queryClient.invalidateQueries({ queryKey: adminKeys.stats })
      ]);
      return secret;
    } finally {
      setCreating(false);
    }
  }

  function closeCreate() {
    setCreateOpen(false);
  }

  return (
    <>
      <Flex justify="space-between" align="center" className="page-header">
        <div>
          <Typography.Title level={2}>Tài khoản</Typography.Title>
          <Typography.Text type="secondary">Cấp tài khoản giảng viên và kiểm soát trạng thái truy cập.</Typography.Text>
        </div>
        <Button type="primary" onClick={() => setCreateOpen(true)}>Tạo giảng viên</Button>
      </Flex>

      <Card className="metric-card">
        {setActive.isError && <Alert showIcon type="error" message="Không thể cập nhật trạng thái tài khoản" style={{ marginBottom: 16 }} />}
        {(lecturers.isError || students.isError) && <Alert showIcon type="error" message="Không thể tải danh sách tài khoản" style={{ marginBottom: 16 }} />}
        <Tabs
          items={[
            {
              key: "lecturers",
              label: "Giảng viên",
              children: (
                <UserActivationTable
                  users={lecturers.data?.items ?? []}
                  loading={lecturers.isLoading}
                  pendingUid={setActive.isPending ? setActive.variables?.uid : undefined}
                  onSetActive={(uid, active) => setActive.mutate({ uid, active })}
                />
              )
            },
            {
              key: "students",
              label: "Sinh viên",
              children: (
                <UserActivationTable
                  users={students.data?.items ?? []}
                  loading={students.isLoading}
                  pendingUid={setActive.isPending ? setActive.variables?.uid : undefined}
                  onSetActive={(uid, active) => setActive.mutate({ uid, active })}
                />
              )
            }
          ]}
        />
      </Card>

      <CreateLecturerModal
        open={createOpen}
        creating={creating}
        onClose={closeCreate}
        onCreate={create}
      />
    </>
  );
}
