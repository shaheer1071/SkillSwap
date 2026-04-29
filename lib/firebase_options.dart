import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBMxmhDxjvh-2KPkbjqRP1QXtg7U95R7Y0',
    appId: '1:617491182687:android:c28823f794bb3c36b157ea',
    messagingSenderId: '617491182687',
    projectId: 'skillswap-afa20',
    databaseURL: 'https://skillswap-afa20-default-rtdb.firebaseio.com',
    storageBucket: 'skillswap-afa20.firebasestorage.app',
  );

  // ── Android config (from google-services.json) ─────────────────────────────

  // ── Web config ──────────────────────────────────────────────────────────────
  // To get real values: Firebase Console → Project Settings → Your apps → Add Web App

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAEZ5XSJUEHtWrxm5cUdcTpUWdibfmi8ek',
    appId: '1:617491182687:web:e4d3fd4444934f5ab157ea',
    messagingSenderId: '617491182687',
    projectId: 'skillswap-afa20',
    authDomain: 'skillswap-afa20.firebaseapp.com',
    databaseURL: 'https://skillswap-afa20-default-rtdb.firebaseio.com',
    storageBucket: 'skillswap-afa20.firebasestorage.app',
    measurementId: 'G-BV42DZESYS',
  );

  // Then replace the values below with those from the "firebaseConfig" object.

  // ── iOS config (add if needed) ──────────────────────────────────────────────
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: 'REPLACE_WITH_IOS_APP_ID',
    messagingSenderId: '617491182687',
    projectId: 'skillswap-afa20',
    storageBucket: 'skillswap-afa20.firebasestorage.app',
    iosBundleId: 'com.skillswap.skillswap',
  );
}