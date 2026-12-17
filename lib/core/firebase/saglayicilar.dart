import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repair/core/firebase/firebase_hizmetleri.dart';

final kimlikDogrulamaSaglayicisi = Provider<FirebaseAuth>(
  (basvuru) => FirebaseHizmetleri.kimlikDogrulama,
);
final veritabaniSaglayicisi = Provider<FirebaseFirestore>(
  (basvuru) => FirebaseHizmetleri.veritabani,
);
final dosyaDeposuSaglayicisi = Provider<FirebaseStorage>(
  (basvuru) => FirebaseHizmetleri.dosyaDeposu,
);
