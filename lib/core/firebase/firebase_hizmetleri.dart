import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

abstract final class FirebaseHizmetleri {
  static const _benzeticiBayragi = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
    defaultValue: true,
  );
  static bool get benzeticilerKullanilmali => kDebugMode && _benzeticiBayragi;
  static bool get baslatildiMi => Firebase.apps.isNotEmpty;

  static FirebaseAuth get kimlikDogrulama => FirebaseAuth.instance;
  static FirebaseFirestore get veritabani => FirebaseFirestore.instance;
  static FirebaseStorage get dosyaDeposu => FirebaseStorage.instance;

  static Future<void> benzeticileriKullan() async {
    const sunucuAdi = String.fromEnvironment(
      'FIREBASE_EMULATOR_HOST',
      defaultValue: '10.0.2.2',
    );
    await kimlikDogrulama.useAuthEmulator(sunucuAdi, 9099);
    veritabani.useFirestoreEmulator(sunucuAdi, 8080);
    await dosyaDeposu.useStorageEmulator(sunucuAdi, 9199);
  }

  /// Yerel Auth, Firestore ve Storage benzeticilerine gerçek istek gönderir.
  static Future<void> baglantilariDogrula() async {
    try {
      if (Firebase.apps.isEmpty) {
        throw StateError('Firebase uygulaması başlatılmamış.');
      }
      final kimlikBilgisi = await kimlikDogrulama.signInAnonymously();
      final kullaniciKimligi = kimlikBilgisi.user!.uid;
      await veritabani.collection('health_checks').doc(kullaniciKimligi).set({
        'dogrulamaZamani': FieldValue.serverTimestamp(),
        'kullaniciKimligi': kullaniciKimligi,
      });
      final saglikBelgesi = await veritabani
          .collection('health_checks')
          .doc(kullaniciKimligi)
          .get();
      if (!saglikBelgesi.exists) {
        throw StateError('Firestore bağlantı kontrolü belge döndürmedi.');
      }
      final dosyaBasvurusu =
          dosyaDeposu.ref('health_checks/$kullaniciKimligi/ping.txt');
      await dosyaBasvurusu
          .putString('RePair Firebase emulator connectivity check');
      final veriBaytlari = await dosyaBasvurusu.getData(1024);
      if (veriBaytlari == null || veriBaytlari.isEmpty) {
        throw StateError('Storage bağlantı kontrolü veri döndürmedi.');
      }
    } catch (hata) {
      debugPrint('Firebase bağlantı kontrolü başarısız: $hata');
      rethrow;
    }
  }
}
