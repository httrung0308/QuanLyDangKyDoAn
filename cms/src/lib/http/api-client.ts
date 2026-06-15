import axios from "axios";
import { appEnv } from "../env/app-env";
import { getAuthToken } from "../firebase/auth";

export interface ApiEnvelope<T> {
  data: T;
  status: string;
  code?: string;
  message?: string;
}

export const apiClient = axios.create({
  baseURL: appEnv.apiBaseUrl
});

apiClient.interceptors.request.use(async (config) => {
  const token = await getAuthToken();
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});
