import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repair/app/yonlendirici.dart';
import 'package:repair/core/theme/uygulama_temasi.dart';

class RePairUygulamasi extends ConsumerWidget {
  const RePairUygulamasi({super.key});

  @override
  Widget build(BuildContext baglam, WidgetRef basvuru) => MaterialApp.router(
        title: 'RePair',
        debugShowCheckedModeBanner: false,
        theme: UygulamaTemasi.acik,
        routerConfig: basvuru.watch(uygulamaYonlendiricisiSaglayicisi),
      );
}
