import {
  browserLocalPersistence,
  getAuth,
  onAuthStateChanged,
  setPersistence,
  signInWithEmailAndPassword,
  signOut,
  updatePassword,
  type User
} from "firebase/auth";
import { appEnv } from "../env/app-env";
import { firebaseApp } from "./firebase-app";

export const auth = getAuth(firebaseApp);
const isE2eMode = import.meta.env.MODE === "e2e";
const e2eRoleKey = "staff-cms:e2e-role";
const e2eAuthChange = "staff-cms:e2e-auth-change";

export class FirebaseConfigurationError extends Error {
  constructor() {
    super("Firebase is not configured. Copy cms/.env.example to cms/.env.local and set VITE_FIREBASE_* values.");
    this.name = "FirebaseConfigurationError";
  }
}

function e2eUser(): User | null {
  const role = window.localStorage.getItem(e2eRoleKey);
  if (role !== "admin" && role !== "lecturer") return null;
  return {
    uid: `${role}-e2e`,
    email: `${role}@e2e.local`,
    getIdToken: async () => `e2e-token-${role}`
  } as unknown as User;
}

export function subscribeToAuth(callback: (user: User | null) => void) {
  if (isE2eMode) {
    const notify = () => callback(e2eUser());
    queueMicrotask(notify);
    window.addEventListener(e2eAuthChange, notify);
    return () => window.removeEventListener(e2eAuthChange, notify);
  }
  return onAuthStateChanged(auth, callback);
}

export async function loginWithEmail(email: string, password: string) {
  if (isE2eMode) {
    const role = email === "admin@e2e.local" ? "admin"
      : email === "lecturer@e2e.local" ? "lecturer"
        : undefined;
    if (!role || password !== "SmokePass123!") throw new Error("Invalid E2E user.");
    window.localStorage.setItem(e2eRoleKey, role);
    window.dispatchEvent(new Event(e2eAuthChange));
    return { user: e2eUser()! };
  }
  if (!appEnv.firebaseConfigured) {
    throw new FirebaseConfigurationError();
  }
  await setPersistence(auth, browserLocalPersistence);
  return signInWithEmailAndPassword(auth, email, password);
}

export function logout() {
  if (isE2eMode) {
    window.localStorage.removeItem(e2eRoleKey);
    window.dispatchEvent(new Event(e2eAuthChange));
    return Promise.resolve();
  }
  return signOut(auth);
}

export async function getAuthToken() {
  if (isE2eMode) return e2eUser()?.getIdToken();
  return auth.currentUser?.getIdToken();
}

export async function changeCurrentPassword(password: string) {
  if (isE2eMode && e2eUser()) return;
  if (!auth.currentUser) {
    throw new Error("No authenticated user.");
  }
  await updatePassword(auth.currentUser, password);
}
