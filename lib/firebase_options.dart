// Generated from the FRUTEM Android Firebase app configuration.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('FRUTEM Web Firebase settings have not been configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase has not yet been configured for this platform. Add its app in Firebase Console first.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBacMW9g9vTp2dS_TVnf6Jq911h-c026zU',
    appId: '1:613172723370:android:532a264de6b92f918ddad3',
    messagingSenderId: '613172723370',
    projectId: 'frutem',
    storageBucket: 'frutem.firebasestorage.app',
  );
}
