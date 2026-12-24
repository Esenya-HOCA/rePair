import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:repair/features/auth/data/oturum_deposu.dart';

class OturumEkrani extends StatefulWidget {
  const OturumEkrani({super.key});
  @override
  State<OturumEkrani> createState() => _OturumDurumu();
}

class _OturumDurumu extends State<OturumEkrani> {
  final depo = OturumDeposu(FirebaseAuth.instance, FirebaseFirestore.instance);
  final formAnahtari = GlobalKey<FormState>();
  final ad = TextEditingController();
  final eposta = TextEditingController();
  final parola = TextEditingController();
  // 0 giriş, 1 kayıt, 2 parola sıfırlama
  int kip = 0;
  bool bekliyor = false;
  bool gizli = true;

  @override
  void dispose() {
    ad.dispose();
    eposta.dispose();
    parola.dispose();
    super.dispose();
  }

  Future<void> calistir(Future<void> Function() islem, {String? basari}) async {
    if (bekliyor) return;
    setState(() => bekliyor = true);
    try {
      await islem();
      if (mounted && basari != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(basari)));
      }
    } catch (hata) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(oturumHatasi(hata))));
    } finally {
      if (mounted) setState(() => bekliyor = false);
    }
  }

  void gonder() {
    if (!formAnahtari.currentState!.validate()) return;
    if (kip == 1) {
      calistir(() => depo.kaydol(ad.text.trim(), eposta.text.trim(), parola.text),
          basari: 'Doğrulama bağlantısı e-posta adresinize gönderildi.');
    } else if (kip == 2) {
      calistir(() => depo.sifreSifirla(eposta.text.trim()),
          basari: 'Adres uygunsa parola sıfırlama bağlantısı gönderilir.');
    } else {
      calistir(() => depo.giris(eposta.text.trim(), parola.text));
    }
  }

  @override
  Widget build(BuildContext baglam) {
    final kullanici = FirebaseAuth.instance.currentUser;
    if (kullanici != null && !kullanici.isAnonymous && !kullanici.emailVerified) {
      return Scaffold(
        appBar: AppBar(title: const Text('E-posta doğrulama')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(Icons.mark_email_unread_outlined, size: 48),
                const SizedBox(height: 16),
                Text('${kullanici.email} adresine gönderilen bağlantıyı açın.'),
                const SizedBox(height: 16),
                FilledButton(onPressed: bekliyor ? null : () => calistir(depo.dogrulamayiYenile,
                  basari: 'Doğrulama durumu yenilendi.'), child: const Text('Doğruladım')),
                TextButton(onPressed: bekliyor ? null : () => calistir(depo.dogrulamayiYenidenGonder,
                  basari: 'Doğrulama bağlantısı gönderildi.'), child: const Text('Yeniden gönder')),
                TextButton(onPressed: bekliyor ? null : () => calistir(depo.cikis), child: const Text('Çıkış')),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('RePair')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: formAnahtari,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(Icons.handyman_outlined, size: 48),
                const SizedBox(height: 16),
                Text(kip == 0 ? 'Giriş yap' : kip == 1 ? 'Hesap oluştur' : 'Parolayı sıfırla',
                  style: Theme.of(baglam).textTheme.headlineSmall),
                const SizedBox(height: 24),
                if (kip == 1) ...[
                  TextFormField(controller: ad, decoration: const InputDecoration(labelText: 'Ad soyad'),
                    validator: (deger) {
                      final uzunluk = (deger ?? '').trim().length;
                      return uzunluk < 2 || uzunluk > 80 ? '2–80 karakter girin.' : null;
                    }),
                  const SizedBox(height: 16),
                ],
                TextFormField(controller: eposta, keyboardType: TextInputType.emailAddress,
                  autocorrect: false, decoration: const InputDecoration(labelText: 'E-posta'),
                  validator: (deger) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((deger ?? '').trim())
                    ? null : 'Geçerli bir e-posta girin.'),
                if (kip != 2) ...[
                  const SizedBox(height: 16),
                  TextFormField(controller: parola, obscureText: gizli,
                    decoration: InputDecoration(labelText: 'Parola',
                      suffixIcon: IconButton(tooltip: 'Parolayı göster veya gizle',
                        onPressed: () => setState(() => gizli = !gizli),
                        icon: Icon(gizli ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                    validator: (deger) => (deger ?? '').length < 6 ? 'En az 6 karakter girin.' : null),
                ],
                const SizedBox(height: 24),
                FilledButton(onPressed: bekliyor ? null : gonder,
                  child: bekliyor ? const CircularProgressIndicator()
                    : Text(kip == 0 ? 'Giriş yap' : kip == 1 ? 'Kayıt ol' : 'Bağlantı gönder')),
                TextButton(onPressed: bekliyor ? null : () => setState(() { kip = kip == 0 ? 1 : 0; parola.clear(); }),
                  child: Text(kip == 0 ? 'Hesap oluştur' : 'Girişe dön')),
                if (kip == 0) TextButton(onPressed: bekliyor ? null : () => setState(() => kip = 2),
                  child: const Text('Parolamı unuttum')),
                if (kullanici?.isAnonymous == true)
                  TextButton(onPressed: () => calistir(depo.cikis), child: const Text('Anonim oturumu kapat')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

