import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyClgDQWEKr1xXKP2kzuaw4FSUOuTM76RSg',
    appId: '1:584146712764:web:2c87c4a0f5c741ae9bb8b9',
    messagingSenderId: '584146712764',
    projectId: 'mbap-assignment-a27b3',
    authDomain: 'mbap-assignment-a27b3.firebaseapp.com',
    storageBucket: 'mbap-assignment-a27b3.firebasestorage.app',
    measurementId: 'G-NC944LVJE1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC6TYMPprHy0bMd_yBkMVbRa8UGps179t0',
    appId: '1:584146712764:android:b830849ee162389e9bb8b9',
    messagingSenderId: '584146712764',
    projectId: 'mbap-assignment-a27b3',
    storageBucket: 'mbap-assignment-a27b3.firebasestorage.app',
  );
}
