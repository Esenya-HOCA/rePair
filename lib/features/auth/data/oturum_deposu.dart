import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class KullaniciProfili {
  const KullaniciProfili(this.kimlik, this.ad, this.eposta, this.rol, this.durum);
  final String kimlik;
  final String ad;
  final String eposta;
  final String rol;
  final String durum;

  factory KullaniciProfili.belgeden(DocumentSnapshot<Map<String, dynamic>> belge) {
    final veri = belge.data()!;
    return KullaniciProfili(belge.id, veri['displayName'] as String,
        veri['email'] as String, veri['role'] as String, veri['accountStatus'] as String);
  }
}

class OturumDeposu {
  OturumDeposu(this.kimlik, this.veritabani);
  final FirebaseAuth kimlik;
  final FirebaseFirestore veritabani;

  Future<void> kaydol(String ad, String eposta, String parola) async {
    final sonuc = await kimlik.createUserWithEmailAndPassword(email: eposta, password: parola);
    await sonuc.user!.updateDisplayName(ad);
    await sonuc.user!.sendEmailVerification();
  }

  Future<void> giris(String eposta, String parola) async {
    await kimlik.signInWithEmailAndPassword(email: eposta, password: parola);
  }

  Future<void> cikis() => kimlik.signOut();
  Future<void> sifreSifirla(String eposta) => kimlik.sendPasswordResetEmail(email: eposta);

  Future<void> dogrulamayiYenidenGonder() async {
    final kullanici = kimlik.currentUser;
    if (kullanici == null) throw StateError('Oturum bulunamadı.');
    await kullanici.sendEmailVerification();
  }

  Future<void> dogrulamayiYenile() async {
    await kimlik.currentUser?.reload();
    await kimlik.currentUser?.getIdToken(true);
  }

  Future<KullaniciProfili> profiliGetir(User kullanici) async {
    await kullanici.getIdToken(true);
    final belge = veritabani.collection('users').doc(kullanici.uid);
    await veritabani.runTransaction((islem) async {
      final mevcut = await islem.get(belge);
      if (!mevcut.exists) {
        final ad = (kullanici.displayName ?? '').trim();
        final guvenliAd = ad.length >= 2 && ad.length <= 80 ? ad : 'RePair kullanıcısı';
        islem.set(belge, {
          'uid': kullanici.uid,
          'email': kullanici.email,
          'displayName': guvenliAd,
          'role': 'CUSTOMER',
          'accountStatus': 'ACTIVE',
          'emailVerified': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
    return KullaniciProfili.belgeden(await belge.get(const GetOptions(source: Source.server)));
  }

  Stream<KullaniciProfili> profiliIzle(String kimlik) => veritabani
      .collection('users').doc(kimlik).snapshots()
      .where((belge) => belge.exists)
      .map(KullaniciProfili.belgeden);

  Future<void> rolTalepEt(String kullaniciKimligi, String rol, String hizmetKimligi) async {
    final kimlik = '${kullaniciKimligi}_$rol';
    await veritabani.collection('role_requests').doc(kimlik).set({
      'userId': kullaniciKimligi,
      'requestedRole': rol,
      'serviceId': hizmetKimligi.trim(),
      'status': 'PENDING',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> kendiTalepleri(String kimlik) =>
      veritabani.collection('role_requests').where('userId', isEqualTo: kimlik).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> bekleyenTalepler() => veritabani
      .collection('role_requests').where('status', isEqualTo: 'PENDING').limit(100).snapshots();

  Future<void> talebiSonuclandir(String talepKimligi, bool onay, String yoneticiKimligi) async {
    final talep = veritabani.collection('role_requests').doc(talepKimligi);
    await veritabani.runTransaction((islem) async {
      final belge = await islem.get(talep);
      final veri = belge.data();
      if (veri == null || veri['status'] != 'PENDING') {
        throw StateError('Talep artık beklemiyor.');
      }
      final profil = veritabani.collection('users').doc(veri['userId'] as String);
      final profilBelgesi = await islem.get(profil);
      if (!profilBelgesi.exists) throw StateError('Profil bulunamadı.');
      islem.update(talep, {
        'status': onay ? 'APPROVED' : 'REJECTED',
        'reviewedBy': yoneticiKimligi,
        'reviewedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (onay) {
        islem.update(profil, {
          'role': veri['requestedRole'],
          'serviceId': veri['serviceId'],
          'roleRequestId': talepKimligi,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }
}

String oturumHatasi(Object hata) {
  if (hata is FirebaseAuthException) {
    switch (hata.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'E-posta veya parola hatalı.';
      case 'email-already-in-use':
        return 'Bu e-posta ile kayıt yapılmış.';
      case 'weak-password':
        return 'Daha güçlü bir parola seçin.';
      case 'invalid-email':
        return 'Geçerli bir e-posta girin.';
      case 'network-request-failed':
        return 'Bağlantınızı kontrol edin.';
      case 'too-many-requests':
        return 'Çok fazla deneme yapıldı. Daha sonra tekrar deneyin.';
      default:
        return 'Oturum işlemi tamamlanamadı.';
    }
  }
  return 'İşlem tamamlanamadı. Bağlantınızı kontrol edip yeniden deneyin.';
}


