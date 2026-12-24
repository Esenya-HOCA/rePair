import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:repair/features/auth/presentation/oturum_ekrani.dart';
import 'package:repair/features/auth/presentation/profil_ekrani.dart';

class OturumYenileyici extends ChangeNotifier {
  OturumYenileyici(FirebaseAuth kimlik) {
    akis = kimlik.userChanges().listen((_) => notifyListeners());
  }
  late final StreamSubscription<User?> akis;
  @override
  void dispose() {
    akis.cancel();
    super.dispose();
  }
}

final uygulamaYonlendiricisiSaglayicisi = Provider<GoRouter>((basvuru) {
  final kimlik = FirebaseAuth.instance;
  final yenileyici = OturumYenileyici(kimlik);
  final yonlendirici = GoRouter(
    initialLocation: '/',
    refreshListenable: yenileyici,
    redirect: (baglam, durum) {
      final kullanici = kimlik.currentUser;
      final hazir = kullanici != null && !kullanici.isAnonymous && kullanici.emailVerified;
      final oturumSayfasi = durum.matchedLocation == '/oturum';
      if (!hazir && !oturumSayfasi) return '/oturum';
      if (hazir && oturumSayfasi) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (baglam, durum) => const ProfilKapisi()),
      GoRoute(path: '/oturum', builder: (baglam, durum) => const OturumEkrani()),
    ],
  );
  basvuru.onDispose(() {
    yonlendirici.dispose();
    yenileyici.dispose();
  });
  return yonlendirici;
});


