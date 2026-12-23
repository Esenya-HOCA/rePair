import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:repair/features/products/domain/urun.dart';

class UrunDeposu {
  UrunDeposu(this.veritabani);
  final FirebaseFirestore veritabani;

  CollectionReference<Map<String, dynamic>> get _urunler =>
      veritabani.collection('products');

  Stream<List<Urun>> urunleriIzle(String sahipKimligi) =>
      _urunler.where('ownerId', isEqualTo: sahipKimligi).limit(100).snapshots().map(
        (sonuc) => [
          for (final belge in sonuc.docs)
            if (belge.data()['archivedAt'] == null)
              Urun(
                kimlik: belge.id,
                sahipKimligi: belge.data()['ownerId'] as String,
                kategoriKimligi: belge.data()['categoryId'] as String,
                markaKimligi: belge.data()['brandId'] as String,
                model: belge.data()['model'] as String,
                takmaAd: belge.data()['nickname'] as String?,
              ),
        ],
      );

  Future<List<UrunSecenegi>> kategorileriGetir() async {
    final sonuc = await veritabani.collection('product_categories').limit(100).get();
    return [
      for (final belge in sonuc.docs)
        if (belge.data()['isActive'] != false && belge.data()['name'] is String)
          UrunSecenegi(belge.id, belge.data()['name'] as String),
    ];
  }

  Future<List<UrunSecenegi>> markalariGetir() async {
    final sonuc = await veritabani.collection('brands').limit(100).get();
    return [
      for (final belge in sonuc.docs)
        if (belge.data()['isActive'] != false && belge.data()['name'] is String)
          UrunSecenegi(
            belge.id, belge.data()['name'] as String,
            kategoriKimlikleri: List<String>.from(belge.data()['categoryIds'] as List? ?? const []),
          ),
    ];
  }

  Future<void> olustur(Urun urun) async {
    await _urunler.add({
      'ownerId': urun.sahipKimligi,
      'categoryId': urun.kategoriKimligi,
      'brandId': urun.markaKimligi,
      'model': urun.model,
      'nickname': urun.takmaAd,
      'warrantyStatus': 'UNKNOWN',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> guncelle(Urun urun) => _urunler.doc(urun.kimlik).update({
    'model': urun.model,
    'nickname': urun.takmaAd,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> arsivle(String kimlik) => _urunler.doc(kimlik).update({
    'archivedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

