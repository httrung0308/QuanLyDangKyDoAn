import { useQuery } from "@tanstack/react-query";
import { useAuthSession } from "../context/auth-session-context";
import { normalizeStaffUser } from "./normalize-staff-user";
import { currentUserQueryKey } from "./current-user-query-key";
import type { StaffUserResponse } from "../types/staff-user";
import { apiClient, type ApiEnvelope } from "../../../lib/http/api-client";

export function useCurrentUserQuery() {
  const { firebaseUser } = useAuthSession();
  return useQuery({
    queryKey: currentUserQueryKey(firebaseUser?.uid),
    queryFn: async () => {
      const response = await apiClient.get<ApiEnvelope<StaffUserResponse>>("/users/me");
      return normalizeStaffUser(response.data.data);
    },
    enabled: Boolean(firebaseUser)
  });
}
