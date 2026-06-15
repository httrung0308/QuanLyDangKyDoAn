import { beforeEach, describe, expect, it, vi } from "vitest";

const setPersistence = vi.fn();
const signInWithEmailAndPassword = vi.fn();

vi.mock("firebase/app", () => ({
  getApp: vi.fn(),
  getApps: vi.fn(() => []),
  initializeApp: vi.fn(() => ({}))
}));

vi.mock("firebase/auth", () => ({
  browserLocalPersistence: "local",
  getAuth: vi.fn(() => ({})),
  onAuthStateChanged: vi.fn(),
  setPersistence,
  signInWithEmailAndPassword,
  signOut: vi.fn(),
  updatePassword: vi.fn()
}));

async function importAuthWithFirebaseConfigured(firebaseConfigured: boolean) {
  vi.resetModules();
  vi.doMock("../env/app-env", () => ({
    appEnv: {
      apiBaseUrl: "http://localhost:8080/api/v1",
      firebaseConfigured,
      firebase: {
        apiKey: firebaseConfigured ? "real-api-key" : "dev-local-api-key",
        authDomain: "dev-local.firebaseapp.com",
        projectId: "dev-local",
        appId: "1:000000000000:web:devlocal"
      }
    }
  }));
  return import("./auth");
}

describe("Firebase auth", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("does not call Firebase sign-in when local dev config is missing", async () => {
    const { FirebaseConfigurationError, loginWithEmail } = await importAuthWithFirebaseConfigured(false);

    await expect(loginWithEmail("admin@test.local", "password")).rejects.toBeInstanceOf(FirebaseConfigurationError);
    expect(setPersistence).not.toHaveBeenCalled();
    expect(signInWithEmailAndPassword).not.toHaveBeenCalled();
  });

  it("uses Firebase sign-in when Firebase config is present", async () => {
    signInWithEmailAndPassword.mockResolvedValue({ user: { uid: "staff" } });
    const { loginWithEmail } = await importAuthWithFirebaseConfigured(true);

    await loginWithEmail("admin@test.local", "password");

    expect(setPersistence).toHaveBeenCalledWith(expect.anything(), "local");
    expect(signInWithEmailAndPassword).toHaveBeenCalledWith(expect.anything(), "admin@test.local", "password");
  });
});
