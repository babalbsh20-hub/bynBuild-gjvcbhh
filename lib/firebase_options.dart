// Replace these placeholder values with your Firebase Android app settings.
// Firebase Console > Project settings > Your apps > Android.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('This starter project is configured for Android only.');
    }
    return const FirebaseOptions(
      apiKey: 'PASTE_FIREBASE_API_KEY_HERE',
      appId: '1:000000000000:android:0000000000000000000000',
      messagingSenderId: '000000000000',
      projectId: 'PASTE_FIREBASE_PROJECT_ID_HERE',
      storageBucket: 'PASTE_FIREBASE_PROJECT_ID_HERE.appspot.com',
    );
  }
}
