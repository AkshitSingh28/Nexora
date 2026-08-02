// Firebase Admin SDK for server-side reads (SSR/SSG of public listing pages and
// Route Handlers). Lazily initialized so the app builds/runs without admin
// credentials during local development — server reads simply fall back to the
// client SDK path when this is unavailable.
//
// In production (Firebase App Hosting) credentials are provided by the runtime
// via Application Default Credentials, so no service-account JSON is committed.
import { cert, getApps, initializeApp, type App } from "firebase-admin/app";
import { getFirestore, type Firestore } from "firebase-admin/firestore";

let cachedApp: App | null = null;

export function getAdminApp(): App | null {
  if (cachedApp) return cachedApp;
  if (getApps().length) {
    cachedApp = getApps()[0];
    return cachedApp;
  }

  try {
    const projectId = process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID;
    const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
    const privateKey = process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, "\n");

    if (clientEmail && privateKey && projectId) {
      cachedApp = initializeApp({
        credential: cert({ projectId, clientEmail, privateKey }),
      });
    } else {
      // Application Default Credentials (App Hosting / GCP runtime).
      cachedApp = initializeApp({ projectId });
    }
    return cachedApp;
  } catch {
    // No credentials available (e.g. local dev) — caller falls back to client SDK.
    return null;
  }
}

export function getAdminDb(): Firestore | null {
  const adminApp = getAdminApp();
  return adminApp ? getFirestore(adminApp) : null;
}
