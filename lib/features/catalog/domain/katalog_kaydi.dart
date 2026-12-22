class KatalogKaydi {
  const KatalogKaydi({
    required this.kimlik,
    required this.ad,
    required this.aciklama,
    required this.ayrintilar,
  });

  final String kimlik;
  final String ad;
  final String aciklama;
  final Map<String, String> ayrintilar;
}

enum KesifBolumu {
  kategoriler('product_categories', 'Kategoriler', 'Ürün türlerini keşfet'),
  markalar('brands', 'Markalar', 'Ürün markalarını incele'),
  servisler('service_providers', 'Servisler', 'Onarım servislerini keşfet');

  const KesifBolumu(this.koleksiyon, this.baslik, this.aciklama);
  final String koleksiyon;
  final String baslik;
  final String aciklama;
}
