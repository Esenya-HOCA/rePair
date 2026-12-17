import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:repair/features/bootstrap/presentation/baslangic_ekrani.dart';

final uygulamaYonlendiricisiSaglayicisi =
    Provider<GoRouter>((basvuru) => GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              name: 'baslangic',
              builder: (baglam, durum) => const BaslangicEkrani(),
            ),
          ],
        ));
