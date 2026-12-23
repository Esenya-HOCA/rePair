class Urun {
  const Urun({
    required this.kimlik,
    required this.sahipKimligi,
    required this.kategoriKimligi,
    required this.markaKimligi,
    required this.model,
    this.takmaAd,
  });

  final String kimlik;
  final String sahipKimligi;
  final String kategoriKimligi;
  final String markaKimligi;
  final String model;
  final String? takmaAd;
}

class UrunSecenegi {
  const UrunSecenegi(this.kimlik, this.ad, {this.kategoriKimlikleri = const []});
  final String kimlik;
  final String ad;
  final List<String> kategoriKimlikleri;
}

