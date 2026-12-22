import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:repair/features/catalog/domain/katalog_kaydi.dart';

class KatalogDeposu {
  KatalogDeposu(this.veritabani);
  final FirebaseFirestore veritabani;

  Future<List<KatalogKaydi>> kayitlariGetir(KesifBolumu bolum) async {
    final sonuc =
        await veritabani.collection(bolum.koleksiyon).limit(100).get();
    final kayitlar = <KatalogKaydi>[];
    for (final belge in sonuc.docs) {
      final veri = belge.data();
      if (veri['isActive'] == false) continue;
      final ayrintilar = <String, String>{};
      if (bolum == KesifBolumu.servisler) {
        final puan = veri['ratingAverage'];
        if (puan is num) ayrintilar['Ortalama puan'] = puan.toStringAsFixed(1);
        final sayi = veri['ratingCount'];
        if (sayi is num) ayrintilar['Değerlendirme'] = '$sayi';
      }
      kayitlar.add(KatalogKaydi(
        kimlik: belge.id,
        ad: (veri['name'] as String?) ?? 'Adsız kayıt',
        aciklama: (veri['description'] as String?) ?? '',
        ayrintilar: ayrintilar,
      ));
    }
    kayitlar.sort((a, b) => a.ad.toLowerCase().compareTo(b.ad.toLowerCase()));
    return kayitlar;
  }
}
