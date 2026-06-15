import { createContext, useContext, useEffect, useMemo, useState, type PropsWithChildren } from "react";
import type { User } from "firebase/auth";
import { subscribeToAuth } from "../../../lib/firebase/auth";
import { queryClient } from "../../../lib/query/query-client";
import { currentUserQueryRoot } from "../api/current-user-query-key";

interface AuthSession {
  firebaseUser: User | null;
  loading: boolean;
}

const AuthSessionContext = createContext<AuthSession | undefined>(undefined);

export function AuthSessionProvider({ children }: PropsWithChildren) {
  const [firebaseUser, setFirebaseUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => subscribeToAuth((user) => {
    setFirebaseUser(user);
    setLoading(false);
    void queryClient.removeQueries({ queryKey: currentUserQueryRoot });
  }), []);

  const value = useMemo(() => ({ firebaseUser, loading }), [firebaseUser, loading]);
  return <AuthSessionContext.Provider value={value}>{children}</AuthSessionContext.Provider>;
}

export function useAuthSession() {
  const value = useContext(AuthSessionContext);
  if (!value) {
    throw new Error("useAuthSession must be used within AuthSessionProvider.");
  }
  return value;
}
