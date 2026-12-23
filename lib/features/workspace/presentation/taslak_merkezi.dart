import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:repair/features/workspace/data/taslak_deposu.dart';

class AlanTanimi {
  const AlanTanimi(this.ad, {this.enAz = 1, this.enCok = 200, this.sayi = false});
  final String ad;
  final int enAz;
  final int enCok;
  final bool sayi;
}

class BolumTanimi {
  const BolumTanimi(this.ad, this.simge, this.alanlar);
  final String ad;
  final IconData simge;
  final List<AlanTanimi> alanlar;
}

const bolumler = <BolumTanimi>[
  BolumTanimi('Ürünlerim', Icons.devices_other_outlined, [
    AlanTanimi('Model', enCok: 100), AlanTanimi('Kategori'), AlanTanimi('Marka'),
  ]),
  BolumTanimi('Onarım talepleri', Icons.build_outlined, [
    AlanTanimi('Başlık', enAz: 5, enCok: 100),
    AlanTanimi('Arıza açıklaması', enAz: 20, enCok: 3000),
    AlanTanimi('Ürün'),
  ]),
  BolumTanimi('Servisler', Icons.home_repair_service_outlined, [
    AlanTanimi('Servis adı'), AlanTanimi('Hizmet açıklaması', enCok: 2000),
  ]),
  BolumTanimi('Teklifler', Icons.request_quote_outlined, [
    AlanTanimi('Talep'), AlanTanimi('Tutar (TL)', sayi: true),
    AlanTanimi('Açıklama', enAz: 10, enCok: 2000),
  ]),
  BolumTanimi('Randevular', Icons.calendar_month_outlined, [
    AlanTanimi('Talep'), AlanTanimi('Tarih ve saat'), AlanTanimi('Süre (dakika)', sayi: true),
  ]),
  BolumTanimi('Onarım takibi', Icons.timeline_outlined, [
    AlanTanimi('Talep'), AlanTanimi('Aşama'), AlanTanimi('Not', enCok: 1000),
  ]),
  BolumTanimi('Mesajlar', Icons.chat_bubble_outline, [
    AlanTanimi('Talep'), AlanTanimi('Mesaj', enCok: 2000),
  ]),
  BolumTanimi('Servis geçmişi', Icons.history_outlined, [
    AlanTanimi('Talep'), AlanTanimi('İş özeti', enCok: 3000),
  ]),
  BolumTanimi('Garantiler', Icons.verified_outlined, [
    AlanTanimi('Ürün'), AlanTanimi('Başlangıç tarihi'), AlanTanimi('Bitiş tarihi'),
  ]),
  BolumTanimi('Değerlendirmeler', Icons.star_outline, [
    AlanTanimi('Talep'), AlanTanimi('Puan (1–5)', sayi: true),
    AlanTanimi('Yorum', enCok: 2000),
  ]),
  BolumTanimi('Şikâyetler', Icons.report_outlined, [
    AlanTanimi('Konu'), AlanTanimi('Açıklama', enAz: 20, enCok: 3000),
  ]),
  BolumTanimi('Bildirimler', Icons.notifications_outlined, [
    AlanTanimi('Başlık', enCok: 100), AlanTanimi('İçerik', enCok: 1000),
  ]),
  BolumTanimi('Teknisyen profili', Icons.engineering_outlined, [
    AlanTanimi('Ad'), AlanTanimi('Uzmanlık'), AlanTanimi('Biyografi', enCok: 1000),
  ]),
  BolumTanimi('Servis ekibi', Icons.groups_outlined, [
    AlanTanimi('Ekip üyesi'), AlanTanimi('Uzmanlık'),
  ]),
  BolumTanimi('Rapor notları', Icons.bar_chart_outlined, [
    AlanTanimi('Rapor başlığı'), AlanTanimi('Açıklama', enCok: 3000),
  ]),
];

const bolumKimlikleri = <String>[
  'products', 'requests', 'services', 'offers', 'appointments',
  'tracking', 'messages', 'history', 'warranties', 'reviews',
  'complaints', 'notifications', 'technician', 'team', 'reports',
];

class TaslakMerkezi extends StatelessWidget {
  const TaslakMerkezi({super.key});

  @override
  Widget build(BuildContext baglam) {
    final kullanici = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('İşlem taslakları')),
      body: kullanici == null
        ? const Center(child: Text('Bulut taslakları için oturum açılması gerekiyor.'))
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Taslaklar Firestore üzerinde saklanır.'),
                  for (var sira = 0; sira < bolumler.length; sira++)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Icon(bolumler[sira].simge)),
                        title: Text(bolumler[sira].ad),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(baglam).push(MaterialPageRoute<void>(
                          builder: (_) => TaslakListeEkrani(
                            bolum: bolumler[sira],
                            bolumKimligi: bolumKimlikleri[sira],
                            depo: TaslakDeposu(FirebaseFirestore.instance, kullanici.uid),
                          ),
                        )),
                      ),
                    ),
                ],
              ),
            ),
          ),
    );
  }
}

class TaslakListeEkrani extends StatefulWidget {
  const TaslakListeEkrani({super.key, required this.bolum, required this.bolumKimligi, required this.depo});
  final BolumTanimi bolum;
  final String bolumKimligi;
  final TaslakDeposu depo;

  @override
  State<TaslakListeEkrani> createState() => _TaslakListeDurumu();
}

class _TaslakListeDurumu extends State<TaslakListeEkrani> {
  late final Stream<List<TaslakKaydi>> akis = widget.depo.izle(widget.bolumKimligi);
  String arama = '';

  Future<void> duzenle([TaslakKaydi? kayit]) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => TaslakFormEkrani(
        bolum: widget.bolum, bolumKimligi: widget.bolumKimligi,
        depo: widget.depo, kayit: kayit,
      ),
    ));
  }

  Future<void> sil(TaslakKaydi kayit) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (baglam) => AlertDialog(
        title: const Text('Taslak silinsin mi?'),
        content: const Text('Bu işlem geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(baglam, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(baglam, true), child: const Text('Sil')),
        ],
      ),
    );
    if (onay != true || !mounted) return;
    try {
      await widget.depo.sil(kayit.kimlik);
    } catch (_) {
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Taslak silinemedi.')),
      ); }
    }
  }

  @override
  Widget build(BuildContext baglam) => Scaffold(
    appBar: AppBar(title: Text(widget.bolum.ad)),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => duzenle(), icon: const Icon(Icons.add), label: const Text('Taslak ekle'),
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(labelText: 'Taslaklarda ara', prefixIcon: Icon(Icons.search)),
            onChanged: (deger) => setState(() => arama = deger.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<TaslakKaydi>>(
            stream: akis,
            builder: (baglam, anlikGoruntu) {
              if (anlikGoruntu.hasError) {
                return const Center(child: Text('Taslaklar yüklenemedi.'));
              }
              if (!anlikGoruntu.hasData) return const Center(child: CircularProgressIndicator());
              final kayitlar = anlikGoruntu.data!.where(
                (kayit) => kayit.degerler.values.any((deger) => deger.toLowerCase().contains(arama)),
              ).toList();
              if (kayitlar.isEmpty) return const Center(child: Text('Gösterilecek taslak yok.'));
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: kayitlar.length,
                itemBuilder: (baglam, sira) {
                  final kayit = kayitlar[sira];
                  return ListTile(
                    title: Text(kayit.degerler[widget.bolum.alanlar.first.ad] ?? 'Taslak'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (secim) {
                        if (secim == 'sil') { sil(kayit); } else { duzenle(kayit); }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'duzenle', child: Text('Düzenle')),
                        PopupMenuItem(value: 'sil', child: Text('Sil')),
                      ],
                    ),
                    onTap: () => Navigator.of(baglam).push(MaterialPageRoute<void>(
                      builder: (_) => TaslakAyrintiEkrani(bolum: widget.bolum, kayit: kayit),
                    )),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}

class TaslakAyrintiEkrani extends StatelessWidget {
  const TaslakAyrintiEkrani({super.key, required this.bolum, required this.kayit});
  final BolumTanimi bolum;
  final TaslakKaydi kayit;

  @override
  Widget build(BuildContext baglam) => Scaffold(
    appBar: AppBar(title: const Text('Taslak ayrıntısı')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Icon(bolum.simge, size: 40),
        Text(bolum.ad, style: Theme.of(baglam).textTheme.headlineSmall),
        for (final alan in bolum.alanlar)
          ListTile(title: Text(alan.ad), subtitle: Text(kayit.degerler[alan.ad] ?? '')),
      ],
    ),
  );
}

class TaslakFormEkrani extends StatefulWidget {
  const TaslakFormEkrani({super.key, required this.bolum, required this.bolumKimligi, required this.depo, this.kayit});
  final BolumTanimi bolum;
  final String bolumKimligi;
  final TaslakDeposu depo;
  final TaslakKaydi? kayit;

  @override
  State<TaslakFormEkrani> createState() => _TaslakFormDurumu();
}

class _TaslakFormDurumu extends State<TaslakFormEkrani> {
  final formAnahtari = GlobalKey<FormState>();
  bool kaydediliyor = false;
  late final Map<String, TextEditingController> denetleyiciler = {
    for (final alan in widget.bolum.alanlar)
      alan.ad: TextEditingController(text: widget.kayit?.degerler[alan.ad]),
  };

  @override
  void dispose() {
    for (final denetleyici in denetleyiciler.values) { denetleyici.dispose(); }
    super.dispose();
  }

  Future<void> kaydet() async {
    if (kaydediliyor || !formAnahtari.currentState!.validate()) return;
    setState(() => kaydediliyor = true);
    try {
      await widget.depo.kaydet(widget.bolumKimligi, {
        for (final alan in widget.bolum.alanlar) alan.ad: denetleyiciler[alan.ad]!.text.trim(),
      }, kimlik: widget.kayit?.kimlik);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Taslak kaydedilemedi.')),
      ); }
    } finally {
      if (mounted) setState(() => kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext baglam) => Scaffold(
    appBar: AppBar(title: Text('${widget.bolum.ad} taslağı')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Form(
          key: formAnahtari,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final alan in widget.bolum.alanlar) ...[
                TextFormField(
                  controller: denetleyiciler[alan.ad],
                  keyboardType: alan.sayi ? TextInputType.number : TextInputType.text,
                  maxLines: alan.enCok > 200 ? 4 : 1,
                  decoration: InputDecoration(labelText: alan.ad),
                  validator: (deger) {
                    final metin = (deger ?? '').trim();
                    if (metin.length < alan.enAz || metin.length > alan.enCok) {
                      return '${alan.enAz}–${alan.enCok} karakter girin.';
                    }
                    if (alan.sayi) {
                      final sayi = double.tryParse(metin.replaceAll(',', '.'));
                      if (sayi == null || !sayi.isFinite || sayi <= 0) return 'Pozitif bir sayı girin.';
                      if (alan.ad == 'Puan (1–5)' && (sayi > 5 || sayi != sayi.roundToDouble())) {
                        return '1–5 arasında tam sayı girin.';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              FilledButton.icon(
                onPressed: kaydediliyor ? null : kaydet,
                icon: kaydediliyor
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined),
                label: const Text('Taslağı kaydet'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}



