import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:repair/features/auth/data/oturum_deposu.dart';
import 'package:repair/features/catalog/presentation/katalog_ekranlari.dart';

class ProfilKapisi extends StatefulWidget {
  const ProfilKapisi({super.key});
  @override
  State<ProfilKapisi> createState() => _ProfilKapisiDurumu();
}

class _ProfilKapisiDurumu extends State<ProfilKapisi> {
  late final OturumDeposu depo = OturumDeposu(FirebaseAuth.instance, FirebaseFirestore.instance);
  late Future<KullaniciProfili> yukleme = depo.profiliGetir(FirebaseAuth.instance.currentUser!);

  @override
  Widget build(BuildContext baglam) => FutureBuilder<KullaniciProfili>(
    future: yukleme,
    builder: (baglam, sonuc) {
      if (sonuc.hasError) {
        return Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Profil yüklenemedi.'),
          TextButton(onPressed: () => setState(() {
            yukleme = depo.profiliGetir(FirebaseAuth.instance.currentUser!);
          }), child: const Text('Yeniden dene')),
          TextButton(onPressed: depo.cikis, child: const Text('Çıkış')),
        ])));
      }
      if (!sonuc.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      return StreamBuilder<KullaniciProfili>(
        stream: depo.profiliIzle(sonuc.data!.kimlik),
        initialData: sonuc.data,
        builder: (baglam, profil) {
          if (profil.hasError) {
            return Scaffold(body: Center(child: TextButton(
              onPressed: depo.cikis, child: const Text('Profil okunamadı · Çıkış yap'))));
          }
          if (profil.data?.durum != 'ACTIVE') {
            return Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Hesabınız şu anda etkin değil.'),
              TextButton(onPressed: depo.cikis, child: const Text('Çıkış yap')),
            ])));
          }
          return KesifAnaEkrani(rol: profil.data!.rol);
        },
      );
    },
  );
}

class ProfilEkrani extends StatefulWidget {
  const ProfilEkrani({super.key});
  @override
  State<ProfilEkrani> createState() => _ProfilEkraniDurumu();
}

class _ProfilEkraniDurumu extends State<ProfilEkrani> {
  final depo = OturumDeposu(FirebaseAuth.instance, FirebaseFirestore.instance);
  final hizmet = TextEditingController();
  String rol = 'TECHNICIAN';
  bool bekliyor = false;
  final formAnahtari = GlobalKey<FormState>();
  @override
  void dispose() { hizmet.dispose(); super.dispose(); }

  Future<void> talepEt() async {
    if (bekliyor || !formAnahtari.currentState!.validate()) return;
    setState(() => bekliyor = true);
    try {
      await depo.rolTalepEt(FirebaseAuth.instance.currentUser!.uid, rol, hizmet.text);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rol talebi gönderildi.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Talep gönderilemedi. Aynı rol için önceki talebi kontrol edin.')));
    } finally {
      if (mounted) setState(() => bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext baglam) {
    final kullanici = FirebaseAuth.instance.currentUser;
    if (kullanici == null) return const Scaffold(body: Center(child: Text('Oturum kapalı.')));
    return Scaffold(
      appBar: AppBar(title: const Text('Profil ve roller')),
      body: StreamBuilder<KullaniciProfili>(
        stream: depo.profiliIzle(kullanici.uid),
        builder: (baglam, sonuc) {
          if (sonuc.hasError) return const Center(child: Text('Profil yüklenemedi.'));
          if (!sonuc.hasData) return const Center(child: CircularProgressIndicator());
          final profil = sonuc.data!;
          return Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Text(profil.ad, style: Theme.of(baglam).textTheme.headlineSmall),
              Text(profil.eposta),
              ListTile(leading: const Icon(Icons.badge_outlined), title: Text(rolAdi(profil.rol))),
              if (profil.rol == 'PLATFORM_ADMIN')
                FilledButton.icon(onPressed: () => Navigator.of(baglam).push(MaterialPageRoute<void>(
                  builder: (_) => const RolYonetimiEkrani(),
                )), icon: const Icon(Icons.admin_panel_settings_outlined), label: const Text('Rol taleplerini yönet')),
              if (profil.rol != 'PLATFORM_ADMIN') ...[
                const Divider(height: 32),
                Text('Rol talebi', style: Theme.of(baglam).textTheme.titleLarge),
                const SizedBox(height: 12),
                Form(key: formAnahtari, child: Column(children: [
                  DropdownButtonFormField<String>(
                    initialValue: rol,
                    decoration: const InputDecoration(labelText: 'İstenen rol'),
                    items: const [
                      DropdownMenuItem(value: 'TECHNICIAN', child: Text('Teknisyen')),
                      DropdownMenuItem(value: 'SERVICE_MANAGER', child: Text('Servis yöneticisi')),
                    ],
                    onChanged: (deger) { if (deger != null) setState(() => rol = deger); },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(controller: hizmet, decoration: const InputDecoration(labelText: 'Servis kimliği'),
                    validator: (deger) => (deger ?? '').trim().isEmpty ? 'Servis kimliğini girin.' : null),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: bekliyor ? null : talepEt, child: const Text('Talep gönder')),
                ])),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: depo.kendiTalepleri(kullanici.uid),
                  builder: (baglam, talepler) {
                    if (talepler.hasError) return const Text('Talepler yüklenemedi.');
                    if (!talepler.hasData) return const SizedBox.shrink();
                    return Column(children: [
                      for (final belge in talepler.data!.docs)
                        ListTile(title: Text(rolAdi(belge.data()['requestedRole'] as String)),
                          subtitle: Text(durumAdi(belge.data()['status'] as String))),
                    ]);
                  },
                ),
              ],
              const Divider(height: 32),
              OutlinedButton.icon(onPressed: depo.cikis, icon: const Icon(Icons.logout), label: const Text('Çıkış yap')),
            ]),
          ));
        },
      ),
    );
  }
}

String rolAdi(String rol) => switch (rol) {
  'CUSTOMER' => 'Müşteri',
  'TECHNICIAN' => 'Teknisyen',
  'SERVICE_MANAGER' => 'Servis yöneticisi',
  'PLATFORM_ADMIN' => 'Platform yöneticisi',
  _ => 'Bilinmeyen rol',
};

String durumAdi(String durum) => switch (durum) {
  'PENDING' => 'Bekliyor', 'APPROVED' => 'Onaylandı', 'REJECTED' => 'Reddedildi', _ => durum,
};

class RolYonetimiEkrani extends StatelessWidget {
  const RolYonetimiEkrani({super.key});
  @override
  Widget build(BuildContext baglam) {
    final depo = OturumDeposu(FirebaseAuth.instance, FirebaseFirestore.instance);
    Future<void> sonuclandir(String kimlik, bool onay) async {
      final yonetici = FirebaseAuth.instance.currentUser;
      if (yonetici == null) return;
      final secim = await showDialog<bool>(context: baglam, builder: (baglam) => AlertDialog(
        title: Text(onay ? 'Talep onaylansın mı?' : 'Talep reddedilsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(baglam, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(baglam, true), child: const Text('Onayla')),
        ],
      ));
      if (secim != true || !baglam.mounted) return;
      try {
        await depo.talebiSonuclandir(kimlik, onay, yonetici.uid);
      } catch (_) {
        if (baglam.mounted) {
          ScaffoldMessenger.of(baglam).showSnackBar(
            const SnackBar(content: Text('Talep sonuçlandırılamadı.')));
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Rol talepleri')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: depo.bekleyenTalepler(),
        builder: (baglam, sonuc) {
          if (sonuc.hasError) return const Center(child: Text('Talepler yüklenemedi.'));
          if (!sonuc.hasData) return const Center(child: CircularProgressIndicator());
          if (sonuc.data!.docs.isEmpty) return const Center(child: Text('Bekleyen talep yok.'));
          return ListView(children: [
            for (final belge in sonuc.data!.docs)
              Card(child: ListTile(
                title: Text(rolAdi(belge.data()['requestedRole'] as String)),
                subtitle: Text('Kullanıcı: ${belge.data()['userId']} · Servis: ${belge.data()['serviceId']}'),
                trailing: PopupMenuButton<bool>(
                  onSelected: (onay) => sonuclandir(belge.id, onay),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: true, child: Text('Onayla')),
                    PopupMenuItem(value: false, child: Text('Reddet')),
                  ],
                ),
              )),
          ]);
        },
      ),
    );
  }
}




