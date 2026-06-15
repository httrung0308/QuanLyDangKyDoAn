export const currentUserQueryRoot = ["current-user"] as const;

export function currentUserQueryKey(uid?: string) {
  return [...currentUserQueryRoot, uid ?? "anonymous"] as const;
}
