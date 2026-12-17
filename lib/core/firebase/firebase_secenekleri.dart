import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Yerel Firebase Emulator Suite seçenekleri.
abstract final class VarsayilanFirebaseSecenekleri {
  static const benzetici = FirebaseOptions(
    apiKey: 'demo-repair-emulator',
    appId: '1:1234567890:android:demo-repair',
    messagingSenderId: '1234567890',
    projectId: 'demo-repair',
    storageBucket: 'demo-repair.appspot.com',
  );

  static FirebaseOptions get gecerliPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
          'RePair şu anda yalnız Android platformunu destekler.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return benzetici;
      default:
        throw UnsupportedError(
            'RePair şu anda yalnız Android platformunu destekler.');
    }
  }
}
