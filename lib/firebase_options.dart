import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Placeholder untuk pengembangan lokal dengan Firebase Emulator Suite.
/// ponytail: isi placeholder `demo-wibakery` agar app bisa jalan offline
/// melawan emulator tanpa project cloud. Upgrade path: jalankan
/// `firebase login` lalu `flutterfire configure --project=NAMA_PROJECT`
/// untuk menghasilkan file ini secara resmi dari CLI.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDemoApiKeyPlaceholder',
    appId: '1:123456789012:web:0000000000000000000000',
    messagingSenderId: '123456789012',
    projectId: 'demo-wibakery',
    authDomain: 'demo-wibakery.firebaseapp.com',
    storageBucket: 'demo-wibakery.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDemoApiKeyPlaceholder',
    appId: '1:123456789012:android:0000000000000000000000',
    messagingSenderId: '123456789012',
    projectId: 'demo-wibakery',
    storageBucket: 'demo-wibakery.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDemoApiKeyPlaceholder',
    appId: '1:123456789012:ios:0000000000000000000000',
    messagingSenderId: '123456789012',
    projectId: 'demo-wibakery',
    storageBucket: 'demo-wibakery.firebasestorage.app',
    iosBundleId: 'com.wib.wibBakery',
  );
}
