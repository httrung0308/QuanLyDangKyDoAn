import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

async function importAppEnv() {
  vi.resetModules();
  return import("./app-env");
}

describe("appEnv", () => {
  beforeEach(() => {
    vi.unstubAllEnvs();
  });

  afterEach(() => {
    vi.unstubAllEnvs();
  });

  it("uses local Firebase placeholders in development when env values are missing", async () => {
    vi.stubEnv("DEV", true);
    vi.stubEnv("VITE_FIREBASE_API_KEY", "");
    vi.stubEnv("VITE_FIREBASE_AUTH_DOMAIN", "");
    vi.stubEnv("VITE_FIREBASE_PROJECT_ID", "");
    vi.stubEnv("VITE_FIREBASE_APP_ID", "");

    const { appEnv } = await importAppEnv();

    expect(appEnv.firebaseConfigured).toBe(false);
    expect(appEnv.firebase).toEqual({
      apiKey: "dev-local-api-key",
      authDomain: "dev-local.firebaseapp.com",
      projectId: "dev-local",
      appId: "1:000000000000:web:devlocal"
    });
  });

  it("still requires Firebase config outside development", async () => {
    vi.stubEnv("DEV", false);
    vi.stubEnv("VITE_API_BASE_URL", "https://api.example.test/api/v1");
    vi.stubEnv("VITE_FIREBASE_API_KEY", "");

    await expect(importAppEnv()).rejects.toThrow("Missing required environment variable: VITE_FIREBASE_API_KEY");
  });

  it("marks Firebase as configured only when every Firebase env value is present", async () => {
    vi.stubEnv("DEV", true);
    vi.stubEnv("VITE_FIREBASE_API_KEY", "real-api-key");
    vi.stubEnv("VITE_FIREBASE_AUTH_DOMAIN", "real-auth-domain");
    vi.stubEnv("VITE_FIREBASE_PROJECT_ID", "real-project-id");
    vi.stubEnv("VITE_FIREBASE_APP_ID", "real-app-id");

    const { appEnv } = await importAppEnv();

    expect(appEnv.firebaseConfigured).toBe(true);
    expect(appEnv.firebase.apiKey).toBe("real-api-key");
  });
});
