import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:repair/features/products/data/urun_deposu.dart';
import 'package:repair/features/products/domain/urun.dart';

class UrunListesiEkrani extends StatefulWidget {
  const UrunListesiEkrani({super.key});

  @override
  State<UrunListesiEkrani> createState() => _UrunListesiDurumu();
}

class _UrunListesiDurumu extends State<UrunListesiEkrani> {
  late final UrunDeposu depo = UrunDeposu(FirebaseFirestore.instance);
  late final String? sahipKimligi = FirebaseAuth.instance.currentUser?.uid;
  late final Stream<List<Urun>>? akis =
      sahipKimligi == null ? null : depo.urunleriIzle(sahipKimligi!);
  String arama = '';

  Future<void> formuAc([Urun? urun]) async {
    if (sahipKimligi == null) return;
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => UrunFormEkrani(depo: depo, sahipKimligi: sahipKimligi!, urun: urun),
    ));
  }

  Future<void> arsivle(Urun urun) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (baglam) => AlertDialog(
        title: const Text('Ürün arşivlensin mi?'),
        content: const Text('Ürün yeni işlemlerde gösterilmez.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(baglam, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(baglam, true), child: const Text('Arşivle')),
        ],
      ),
    );
    if (onay != true || !mounted) return;
    try {
      await depo.arsivle(urun.kimlik);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün arşivlenemedi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext baglam) => Scaffold(
    appBar: AppBar(title: const Text('Ürünlerim')),
    floatingActionButton: sahipKimligi == null ? null : FloatingActionButton.extended(
      onPressed: () => formuAc(),
      icon: const Icon(Icons.add),
      label: const Text('Ürün ekle'),
    ),
    body: akis == null
      ? const Center(child: Text('Ürünlerinizi görmek için oturum açılması gerekiyor.'))
      : Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: const InputDecoration(labelText: 'Ürün ara', prefixIcon: Icon(Icons.search)),
                    onChanged: (deger) => setState(() => arama = deger.trim().toLowerCase()),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<Urun>>(
                    stream: akis,
                    builder: (baglam, anlikGoruntu) {
                      if (anlikGoruntu.hasError) return const Center(child: Text('Ürünler yüklenemedi.'));
                      if (!anlikGoruntu.hasData) return const Center(child: CircularProgressIndicator());
                      final urunler = anlikGoruntu.data!.where((urun) =>
                        ('${urun.model} ${urun.takmaAd ?? ''}').toLowerCase().contains(arama)).toList();
                      if (urunler.isEmpty) return const Center(child: Text('Ürün bulunamadı.'));
                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: urunler.length,
                        itemBuilder: (baglam, sira) {
                          final urun = urunler[sira];
                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(child: Icon(Icons.devices_other_outlined)),
                              title: Text(urun.takmaAd ?? urun.model),
                              subtitle: Text(urun.model),
                              onTap: () => Navigator.of(baglam).push<void>(MaterialPageRoute(
                                builder: (_) => UrunAyrintiEkrani(
                                  urun: urun,
                                  duzenle: () { Navigator.of(baglam).pop(); formuAc(urun); },
                                  arsivle: () { Navigator.of(baglam).pop(); arsivle(urun); },
                                ),
                              )),
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
  );
}

class UrunAyrintiEkrani extends StatelessWidget {
  const UrunAyrintiEkrani({super.key, required this.urun, required this.duzenle, required this.arsivle});
  final Urun urun;
  final VoidCallback duzenle;
  final VoidCallback arsivle;

  @override
  Widget build(BuildContext baglam) => Scaffold(
    appBar: AppBar(title: const Text('Ürün ayrıntısı')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.devices_other_outlined, size: 48),
        Text(urun.takmaAd ?? urun.model, style: Theme.of(baglam).textTheme.headlineSmall),
        ListTile(title: const Text('Model'), subtitle: Text(urun.model)),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: duzenle, icon: const Icon(Icons.edit_outlined), label: const Text('Düzenle')),
        TextButton.icon(onPressed: arsivle, icon: const Icon(Icons.archive_outlined), label: const Text('Arşivle')),
      ],
    ),
  );
}

class UrunFormEkrani extends StatefulWidget {
  const UrunFormEkrani({super.key, required this.depo, required this.sahipKimligi, this.urun});
  final UrunDeposu depo;
  final String sahipKimligi;
  final Urun? urun;

  @override
  State<UrunFormEkrani> createState() => _UrunFormDurumu();
}

class _UrunFormDurumu extends State<UrunFormEkrani> {
  final formAnahtari = GlobalKey<FormState>();
  late final modelDenetleyicisi = TextEditingController(text: widget.urun?.model);
  late final adDenetleyicisi = TextEditingController(text: widget.urun?.takmaAd);
  late final Future<List<List<UrunSecenegi>>> secenekler = widget.urun == null
      ? Future.wait([widget.depo.kategorileriGetir(), widget.depo.markalariGetir()])
      : Future.value([<UrunSecenegi>[], <UrunSecenegi>[]]);
  String? kategori;
  String? marka;
  bool kaydediliyor = false;

  @override
  void dispose() {
    modelDenetleyicisi.dispose();
    adDenetleyicisi.dispose();
    super.dispose();
  }

  Future<void> kaydet() async {
    if (kaydediliyor || !formAnahtari.currentState!.validate()) return;
    if (widget.urun == null && (kategori == null || marka == null)) return;
    final ad = adDenetleyicisi.text.trim();
    final urun = Urun(
      kimlik: widget.urun?.kimlik ?? '',
      sahipKimligi: widget.sahipKimligi,
      kategoriKimligi: widget.urun?.kategoriKimligi ?? kategori!,
      markaKimligi: widget.urun?.markaKimligi ?? marka!,
      model: modelDenetleyicisi.text.trim(),
      takmaAd: ad.isEmpty ? null : ad,
    );
    setState(() => kaydediliyor = true);
    try {
      if (widget.urun == null) {
        await widget.depo.olustur(urun);
      } else {
        await widget.depo.guncelle(urun);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün kaydedilemedi.')));
      }
    } finally {
      if (mounted) setState(() => kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext baglam) => Scaffold(
    appBar: AppBar(title: Text(widget.urun == null ? 'Ürün ekle' : 'Ürünü düzenle')),
    body: FutureBuilder<List<List<UrunSecenegi>>>(
      future: secenekler,
      builder: (baglam, anlikGoruntu) {
        if (anlikGoruntu.hasError) return const Center(child: Text('Katalog yüklenemedi.'));
        if (!anlikGoruntu.hasData) return const Center(child: CircularProgressIndicator());
        final kategoriler = anlikGoruntu.data![0];
        final markalar = anlikGoruntu.data![1].where((secenek) =>
          secenek.kategoriKimlikleri.contains(kategori)).toList();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Form(
              key: formAnahtari,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (widget.urun == null) ...[
                    DropdownButtonFormField<String>(
                      initialValue: kategori,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: [for (final secenek in kategoriler)
                        DropdownMenuItem(value: secenek.kimlik, child: Text(secenek.ad))],
                      onChanged: (deger) => setState(() { kategori = deger; marka = null; }),
                      validator: (deger) => deger == null ? 'Kategori seçin.' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: ValueKey(kategori),
                      initialValue: marka,
                      decoration: const InputDecoration(labelText: 'Marka'),
                      items: [for (final secenek in markalar)
                        DropdownMenuItem(value: secenek.kimlik, child: Text(secenek.ad))],
                      onChanged: kategori == null ? null : (deger) => setState(() => marka = deger),
                      validator: (deger) => deger == null ? 'Marka seçin.' : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: modelDenetleyicisi,
                    decoration: const InputDecoration(labelText: 'Model'),
                    validator: (deger) {
                      final uzunluk = (deger ?? '').trim().length;
                      return uzunluk < 1 || uzunluk > 100 ? '1–100 karakter girin.' : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: adDenetleyicisi,
                    decoration: const InputDecoration(labelText: 'Ürün adı (isteğe bağlı)'),
                    validator: (deger) => (deger ?? '').trim().length > 60 ? 'En çok 60 karakter girin.' : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: kaydediliyor ? null : kaydet, child: const Text('Kaydet')),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}


