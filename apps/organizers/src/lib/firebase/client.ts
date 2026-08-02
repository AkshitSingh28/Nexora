import { getApp, getApps, initializeApp, type FirebaseApp } from "firebase/app";
import { getToken, initializeAppCheck, ReCaptchaEnterpriseProvider, type AppCheck } from "firebase/app-check";
import { getAuth, type Auth } from "firebase/auth";
import { getFirestore, type Firestore } from "firebase/firestore";

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID,
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID
};

const appCheckSiteKey = process.env.NEXT_PUBLIC_FIREBASE_APPCHECK_SITE_KEY;

let services: { app: FirebaseApp; auth: Auth; appCheck: AppCheck; db: Firestore } | null = null;

export function isFirebaseConfigured() {
  return Boolean(firebaseConfig.apiKey && firebaseConfig.authDomain && firebaseConfig.projectId && firebaseConfig.appId && appCheckSiteKey);
}

export function getFirebaseServices() {
  if (!isFirebaseConfigured()) throw new Error("Nexora Organisers Firebase configuration is incomplete.");
  if (!services) {
    const app = getApps().length ? getApp() : initializeApp(firebaseConfig);
    const appCheck = initializeAppCheck(app, {
      provider: new ReCaptchaEnterpriseProvider(appCheckSiteKey!),
      isTokenAutoRefreshEnabled: true
    });
    services = { app, auth: getAuth(app), appCheck, db: getFirestore(app) };
  }
  return services;
}

/** Firestore handle for the shared Nexora project. Organiser reads go straight to
 *  `organizations` / `campus_events`; every write goes through `campusEventApi`. */
export function getDb() {
  return getFirebaseServices().db;
}

export async function getAppCheckToken(forceRefresh = false) {
  const { token } = await getToken(getFirebaseServices().appCheck, forceRefresh);
  return token;
}
