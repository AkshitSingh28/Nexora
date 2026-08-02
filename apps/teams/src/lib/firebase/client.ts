import { getApp, getApps, initializeApp, type FirebaseApp } from "firebase/app";
import { initializeAppCheck, ReCaptchaEnterpriseProvider } from "firebase/app-check";
import { connectAuthEmulator, getAuth, type Auth } from "firebase/auth";
import { connectFirestoreEmulator, getFirestore, type Firestore } from "firebase/firestore";
import { connectFunctionsEmulator, getFunctions, type Functions } from "firebase/functions";
import { connectStorageEmulator, getStorage, type FirebaseStorage } from "firebase/storage";

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID,
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID
};

let services: {
  app: FirebaseApp;
  auth: Auth;
  db: Firestore;
  functions: Functions;
  storage: FirebaseStorage;
} | null = null;
let emulatorConnected = false;
let appCheckInitialized = false;

export function isFirebaseConfigured() {
  return Boolean(
    firebaseConfig.apiKey
    && firebaseConfig.authDomain
    && firebaseConfig.projectId
    && firebaseConfig.storageBucket
    && firebaseConfig.messagingSenderId
    && firebaseConfig.appId
    && process.env.NEXT_PUBLIC_FIREBASE_APPCHECK_SITE_KEY
  );
}

export function getFirebaseServices() {
  if (!isFirebaseConfigured()) {
    throw new Error("Firebase is not configured. Keep demo mode enabled or provide NEXT_PUBLIC_FIREBASE_* variables.");
  }

  if (!services) {
    const app = getApps().length ? getApp() : initializeApp(firebaseConfig);
    const appCheckSiteKey = process.env.NEXT_PUBLIC_FIREBASE_APPCHECK_SITE_KEY;
    if (
      typeof window !== "undefined"
      && appCheckSiteKey
      && !appCheckInitialized
      && process.env.NEXT_PUBLIC_USE_FIREBASE_EMULATORS !== "true"
    ) {
      initializeAppCheck(app, {
        provider: new ReCaptchaEnterpriseProvider(appCheckSiteKey),
        isTokenAutoRefreshEnabled: true
      });
      appCheckInitialized = true;
    }

    services = {
      app,
      auth: getAuth(app),
      db: getFirestore(app),
      functions: getFunctions(app, "asia-south1"),
      storage: getStorage(app)
    };
  }

  if (process.env.NEXT_PUBLIC_USE_FIREBASE_EMULATORS === "true" && !emulatorConnected) {
    connectAuthEmulator(services.auth, "http://127.0.0.1:9099", { disableWarnings: true });
    connectFirestoreEmulator(services.db, "127.0.0.1", 8080);
    connectFunctionsEmulator(services.functions, "127.0.0.1", 5001);
    connectStorageEmulator(services.storage, "127.0.0.1", 9199);
    emulatorConnected = true;
  }

  return services;
}
