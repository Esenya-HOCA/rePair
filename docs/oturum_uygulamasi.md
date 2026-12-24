# Oturum ve rol yönetimi

## Uygulanan akış

E-posta/parola ile kayıt, giriş, parola sıfırlama, e-posta doğrulama ve çıkış
Firebase Authentication üzerinden çalışacak şekilde bağlandı. Oturum değişiklikleri
yönlendiriciye yansır. Doğrulanmış kullanıcı için users profili oluşturulur.
Yeni profil CUSTOMER ve ACTIVE olarak başlar.

Profil menüsünden TECHNICIAN veya SERVICE_MANAGER rolü için mevcut bir servis
kimliğiyle talep gönderilir. PLATFORM_ADMIN bekleyen talepleri inceler ve
onaylar veya reddeder. Onay, profil ve talebi aynı Firestore transaction içinde
günceller. Kullanıcı başına rol türü için tek talep kaydı tutulur.
Bu sürüm her hesap için tek etkin rol saklar.

## Yerel kurulum

firebase.emulator.json, Firestore için firestore.rules dosyasını kullanır.
Firebase CLI ile demo-repair projesinde Auth ve Firestore emülatörlerini başlatın.
Kayıttan sonra doğrulama bağlantısı Auth emülatörü terminalinde görünür.
Bağlantıyı açıp uygulamada Doğruladım düğmesine dokunun.

İlk PLATFORM_ADMIN hesabı uygulamadan atanamaz. Yetkili proje yöneticisi
ilk doğrulanmış kullanıcının users belgesindeki role alanını Firebase Console
veya yerel emülatörde yönetici erişimiyle oluşturur. Rol talebi için
service_providers koleksiyonunda ilgili servis belgesi önceden bulunmalıdır.

## Test

Proje kökünde Firebase CLI mevcutsa şu komut yerel Auth ve Firestore
emülatörlerinde rol akışını sınar.

```powershell
node .firebase-cli/node_modules/firebase-tools/lib/bin/firebase.js emulators:exec --only auth,firestore --config firebase.emulator.json --project demo-repair "node tools/oturum_benzetici_testi.mjs"
```

Test yerel emülatörde rastgele test kullanıcıları ve servis kaydı oluşturur.
Gerçek Firebase projesi için Android Firebase seçenekleri ayrıca yapılandırılmalıdır.
Bu belge canlı ortam dağıtımı yapıldığı anlamına gelmez.


## Örnek veri ve yönetici hazırlama

Auth ve Firestore emülatörleri çalışırken ikinci terminalde:

```powershell
node tools/benzetici_hazirla.mjs
```

Bu komut yerel örnek kategori, marka ve servis oluşturur. Doğrulanmış bir
hesap uygulamayı açıp profilini oluşturduktan sonra komutu yeniden çalıştırın.
Listelenen UID ile yerel yönetici atamak için:

```powershell
node tools/benzetici_hazirla.mjs --admin KULLANICI_UID
```

Araç yalnız 127.0.0.1 üzerindeki demo-repair emülatörüne bağlanır. Veri
dışa aktarımı yapılmazsa emülatör kapanınca örnek kayıtlar kaybolur.

