class TalepTaslagi {
  const TalepTaslagi({required this.baslik, required this.aciklama});

  final String baslik;
  final String aciklama;

  static String? baslikHatasi(String? deger) {
    final metin = (deger ?? '').trim();
    if (metin.length < 5 || metin.length > 100) {
      return 'Başlık 5–100 karakter olmalıdır.';
    }
    return null;
  }

  static String? aciklamaHatasi(String? deger) {
    final metin = (deger ?? '').trim();
    if (metin.length < 20 || metin.length > 3000) {
      return 'Açıklama 20–3000 karakter olmalıdır.';
    }
    return null;
  }
}
