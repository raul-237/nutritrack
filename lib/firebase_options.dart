import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Web not configured.');
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
            'DefaultFirebaseOptions not configured for ${defaultTargetPlatform.name}.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBn0HVTjW2dmBykkzcukbSejexuxEkOGuw',
    appId: '1:610518340717:android:c5eb9f82bb95ec7fd01b64',
    messagingSenderId: '610518340717',
    projectId: 'nutritrack-4bd38',
    storageBucket: 'nutritrack-4bd38.firebasestorage.app',
  );
}
