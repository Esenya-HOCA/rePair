import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repair/app/uygulama.dart';
import 'package:repair/firebase_secenekleri.dart';
import 'package:repair/core/firebase/firebase_hizmetleri.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: VarsayilanFirebaseSecenekleri.gecerliPlatform,
  );
  if (FirebaseHizmetleri.benzeticilerKullanilmali) {
    await FirebaseHizmetleri.benzeticileriKullan();
  }
  runApp(const ProviderScope(child: RePairUygulamasi()));
}
