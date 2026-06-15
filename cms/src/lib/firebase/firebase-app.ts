import { getApp, getApps, initializeApp } from "firebase/app";
import { appEnv } from "../env/app-env";

export const firebaseApp = getApps().length ? getApp() : initializeApp(appEnv.firebase);
