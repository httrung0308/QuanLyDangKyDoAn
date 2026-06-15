import type { PropsWithChildren } from "react";
import { QueryClientProvider } from "@tanstack/react-query";
import { App as AntApp, ConfigProvider } from "antd";
import { BrowserRouter } from "react-router-dom";
import { AuthSessionProvider } from "../../features/auth/context/auth-session-context";
import { queryClient } from "../../lib/query/query-client";
import { antTheme } from "../theme/ant-theme";

export function AppProviders({ children }: PropsWithChildren) {
  return (
    <ConfigProvider theme={antTheme}>
      <AntApp>
        <QueryClientProvider client={queryClient}>
          <AuthSessionProvider>
            <BrowserRouter future={{ v7_relativeSplatPath: true, v7_startTransition: true }}>{children}</BrowserRouter>
          </AuthSessionProvider>
        </QueryClientProvider>
      </AntApp>
    </ConfigProvider>
  );
}
