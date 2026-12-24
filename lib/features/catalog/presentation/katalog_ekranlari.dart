import 'package:repair/features/products/presentation/urun_ekranlari.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:repair/features/auth/presentation/profil_ekrani.dart';
import 'package:repair/features/workspace/presentation/taslak_merkezi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repair/features/catalog/data/katalog_deposu.dart';
import 'package:repair/features/catalog/domain/katalog_kaydi.dart';
import 'package:repair/features/repair_requests/presentation/talep_taslagi_ekrani.dart';

final katalogDeposuSaglayicisi = Provider<KatalogDeposu>(
  (basvuru) => KatalogDeposu(FirebaseFirestore.instance),
);

final katalogKayitlariSaglayicisi =
    FutureProvider.autoDispose.family<List<KatalogKaydi>, KesifBolumu>(
  (basvuru, bolum) =>
      basvuru.watch(katalogDeposuSaglayicisi).kayitlariGetir(bolum),
);

class KesifAnaEkrani extends StatelessWidget {
  const KesifAnaEkrani({super.key, this.rol = 'CUSTOMER'});
  final String rol;

  static const simgeler = [
    Icons.category_outlined,
    Icons.sell_outlined,
    Icons.home_repair_service_outlined,
  ];

  @override
  Widget build(BuildContext baglam) {
    final renkler = Theme.of(baglam).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('RePair'), actions: [
        IconButton(tooltip: 'Profil ve roller', icon: const Icon(Icons.account_circle_outlined),
          onPressed: () => Navigator.of(baglam).push(MaterialPageRoute<void>(builder: (_) => const ProfilEkrani()))),
      ]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: renkler.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.handyman_outlined,
                          color: renkler.onPrimary, size: 36),
                      const SizedBox(height: 20),
                      Text('Onarım dünyanı keşfet',
                          style: Theme.of(baglam)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: renkler.onPrimary,
                                fontWeight: FontWeight.bold,
                              )),
                      const SizedBox(height: 8),
                      Text(
                          'Ürün kategorilerini, markaları ve servisleri incele.',
                          style: TextStyle(color: renkler.onPrimary)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text('Rol: ${rolAdi(rol)}'),
                if (rol == 'PLATFORM_ADMIN')
                  Card(child: ListTile(
                    leading: const Icon(Icons.admin_panel_settings_outlined),
                    title: const Text('Rol taleplerini yönet'),
                    onTap: () => Navigator.of(baglam).push(MaterialPageRoute<void>(
                      builder: (_) => const RolYonetimiEkrani(),
                    )),
                  )),
                const SizedBox(height: 28),
Card(
  child: ListTile(
    leading: const CircleAvatar(child: Icon(Icons.devices_other_outlined)),
    title: const Text('Ürünlerim'),
    subtitle: const Text('Ürünleri listele ve düzenle'),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.of(baglam).push(MaterialPageRoute<void>(
      builder: (_) => const UrunListesiEkrani(),
    )),
  ),
),
                Card(
                  child: ListTile(
                    leading:
                        const CircleAvatar(child: Icon(Icons.build_outlined)),
                    title: const Text('Talep taslağı'),
                    subtitle: const Text('Arıza bilgilerini hazırlayın'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.of(baglam).push(MaterialPageRoute<void>(
                      builder: (_) => const TalepTaslagiEkrani(),
                    )),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
  child: ListTile(
    leading: const CircleAvatar(child: Icon(Icons.dashboard_customize_outlined)),
    title: const Text('İşlem taslakları'),
    subtitle: const Text('15 bölümde taslak hazırlayın'),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.of(baglam).push(MaterialPageRoute<void>(
      builder: (_) => const TaslakMerkezi(),
    )),
  ),
),
Text('Keşfet', style: Theme.of(baglam).textTheme.titleLarge),
                const SizedBox(height: 12),
                for (final bolum in KesifBolumu.values)
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: CircleAvatar(child: Icon(simgeler[bolum.index])),
                      title: Text(bolum.baslik),
                      subtitle: Text(bolum.aciklama),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          Navigator.of(baglam).push(MaterialPageRoute<void>(
                        builder: (_) => KatalogListeEkrani(bolum: bolum),
                      )),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KatalogListeEkrani extends ConsumerStatefulWidget {
  const KatalogListeEkrani({super.key, required this.bolum});
  final KesifBolumu bolum;

  @override
  ConsumerState<KatalogListeEkrani> createState() => _KatalogListeDurumu();
}

class _KatalogListeDurumu extends ConsumerState<KatalogListeEkrani> {
  String arama = '';

  @override
  Widget build(BuildContext baglam) {
    final sonuc = ref.watch(katalogKayitlariSaglayicisi(widget.bolum));
    return Scaffold(
      appBar: AppBar(title: Text(widget.bolum.baslik)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Listede ara',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (deger) =>
                      setState(() => arama = deger.trim().toLowerCase()),
                ),
              ),
              Expanded(
                child: sonuc.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (hata, iz) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                            'Kayıtlar yüklenemedi. Bağlantınızı kontrol edin.'),
                        TextButton(
                          onPressed: () => ref.invalidate(
                              katalogKayitlariSaglayicisi(widget.bolum)),
                          child: const Text('Yeniden dene'),
                        ),
                      ],
                    ),
                  ),
                  data: (kayitlar) {
                    final gorunen = kayitlar
                        .where(
                            (kayit) => kayit.ad.toLowerCase().contains(arama))
                        .toList();
                    if (gorunen.isEmpty) {
                      return Center(
                          child: Text(arama.isEmpty
                              ? 'Henüz kayıt bulunmuyor.'
                              : 'Aramanıza uygun kayıt bulunamadı.'));
                    }
                    return RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(
                            katalogKayitlariSaglayicisi(widget.bolum));
                        await ref.read(
                            katalogKayitlariSaglayicisi(widget.bolum).future);
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: gorunen.length,
                        itemBuilder: (baglam, sira) {
                          final kayit = gorunen[sira];
                          return Card(
                            child: ListTile(
                              title: Text(kayit.ad),
                              subtitle: kayit.aciklama.isEmpty
                                  ? null
                                  : Text(kayit.aciklama,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.of(baglam)
                                  .push(MaterialPageRoute<void>(
                                builder: (_) =>
                                    KatalogAyrintiEkrani(kayit: kayit),
                              )),
                            ),
                          );
                        },
                      ),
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
}

class KatalogAyrintiEkrani extends StatelessWidget {
  const KatalogAyrintiEkrani({super.key, required this.kayit});
  final KatalogKaydi kayit;

  @override
  Widget build(BuildContext baglam) => Scaffold(
        appBar: AppBar(title: const Text('Kayıt ayrıntısı')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(kayit.ad,
                    style: Theme.of(baglam).textTheme.headlineMedium),
                if (kayit.aciklama.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(kayit.aciklama),
                ],
                for (final alan in kayit.ayrintilar.entries)
                  ListTile(title: Text(alan.key), subtitle: Text(alan.value)),
              ],
            ),
          ),
        ),
      );
}






