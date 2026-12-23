import 'package:cloud_firestore/cloud_firestore.dart';

class TaslakKaydi {
  const TaslakKaydi({required this.kimlik, required this.degerler});
  final String kimlik;
  final Map<String, String> degerler;
}

class TaslakDeposu {
  TaslakDeposu(this.veritabani, this.kullaniciKimligi);
  final FirebaseFirestore veritabani;
  final String kullaniciKimligi;

  CollectionReference<Map<String, dynamic>> get _koleksiyon =>
      veritabani.collection('users').doc(kullaniciKimligi).collection('workspace_drafts');

  Stream<List<TaslakKaydi>> izle(String bolumKimligi) =>
      _koleksiyon.where('sectionId', isEqualTo: bolumKimligi).limit(100).snapshots().map(
        (anlikGoruntu) => [
          for (final belge in anlikGoruntu.docs)
            TaslakKaydi(
              kimlik: belge.id,
              degerler: Map<String, String>.from(belge.data()['values'] as Map),
            ),
        ],
      );

  Future<void> kaydet(String bolumKimligi, Map<String, String> degerler, {String? kimlik}) async {
    if (kimlik == null) {
      await _koleksiyon.add({
        'sectionId': bolumKimligi,
        'values': degerler,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _koleksiyon.doc(kimlik).update({
        'values': degerler,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> sil(String kimlik) => _koleksiyon.doc(kimlik).delete();
}

