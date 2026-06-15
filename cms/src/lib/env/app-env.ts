interface AppEnv {
  apiBaseUrl: string;
  firebaseConfigured: boolean;
  firebase: {
    apiKey: string;
    authDomain: string;
    projectId: string;
    appId: string;
  };
}

const devFirebaseDefaults = {
  apiKey: "dev-local-api-key",
  authDomain: "dev-local.firebaseapp.com",
  projectId: "dev-local",
  appId: "1:000000000000:web:devlocal"
};

const firebaseEnvNames = [
  "VITE_FIREBASE_API_KEY",
  "VITE_FIREBASE_AUTH_DOMAIN",
  "VITE_FIREBASE_PROJECT_ID",
  "VITE_FIREBASE_APP_ID"
] as const;

function readRequired(name: string, devDefault?: string) {
  const value = import.meta.env[name];
  if (value) return value;
  if (import.meta.env.DEV && devDefault) return devDefault;
  throw new Error(`Missing required environment variable: ${name}`);
}

function readApiBaseUrl() {
  const value = import.meta.env.VITE_API_BASE_URL;
  if (value) return value;
  if (import.meta.env.DEV) return "http://localhost:8080/api/v1";
  throw new Error("Missing required environment variable: VITE_API_BASE_URL");
}

function hasFirebaseConfig() {
  return firebaseEnvNames.every((name) => Boolean(import.meta.env[name]));
}

export const appEnv: AppEnv = {
  apiBaseUrl: readApiBaseUrl(),
  firebaseConfigured: hasFirebaseConfig(),
  firebase: {
    apiKey: readRequired("VITE_FIREBASE_API_KEY", devFirebaseDefaults.apiKey),
    authDomain: readRequired("VITE_FIREBASE_AUTH_DOMAIN", devFirebaseDefaults.authDomain),
    projectId: readRequired("VITE_FIREBASE_PROJECT_ID", devFirebaseDefaults.projectId),
    appId: readRequired("VITE_FIREBASE_APP_ID", devFirebaseDefaults.appId)
  }
};
