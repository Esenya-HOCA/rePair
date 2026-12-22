# RePair

RePair, onarım hizmetleri için geliştirilen Flutter Android uygulamasıdır.
Gereksinimler ve planlanan modüller [PDD dokümanında](docs/README.md) yer alır.

## Uygulama durumu

Katalog keşfi kategori, marka ve servis listelerini Firestore üzerinden okur.
Listelerde arama, yenileme, ayrıntı ve yükleme/hata/boş durumları bulunur.
Kayıtlar ilgili Firestore koleksiyonlarında bulunmalıdır. Liste araması getirilen
ilk 100 kayıt üzerinde çalışır. Talep, teklif, randevu ve diğer PDD modülleri
henüz tamamlanmamıştır.


## Gereksinimler

- Flutter stable ve Android SDK/Android Studio
- JDK 17
- Android emülatörü veya USB debugging açık cihaz
- Firebase Console projesi gerekmez; yerel Emulator Suite kullanılır.

## Kurulum

1. Flutter ve Android SDK kurun; `flutter doctor --android-licenses` ile lisansları kabul edin.
2. Firebase CLI ve JDK 17 kurun.
3. Emulator Suite'i başlatın (komut aşağıda).
4. `flutter pub get`, `flutter analyze` çalıştırın; ardından `flutter run -d <android-device-id>`.

## Yerel Firebase Emulator Suite

Starter yerel geliştirmede Firebase Emulator Suite'e bağlanır. `npm install --prefix .firebase-cli firebase-tools@14.25.1` ile JDK 17 uyumlu CLI'ı kurun; `node .firebase-cli/node_modules/firebase-tools/lib/bin/firebase.js emulators:start --config firebase.emulator.json --project demo-repair` ile servisleri başlatın. Ardından `flutter run -d <android-device-id>` çalıştığında açılış ekranı anonim Auth oturumu açar, Firestore health belgesi yazıp okur ve Storage dosyası yükleyip indirir. Health-check koleksiyon/yolu yalnız emulator kurallarında açıktır; bu rules dosyalarını Firebase'e deploy etmeyin. Android debug manifest'i local HTTP için cleartext açar; release manifest'te kapalıdır.

Uygulama `Pixel_5` gibi Android emülatöründe çalışır. Emulator Suite bağlantısını kapatmayın; açılış ekranı Auth, Firestore ve Storage bağlantılarını gerçek isteklerle denetler.

## Yapı

`lib/app`: uygulama/router; `lib/core`: ortak Firebase/tema, repository/service sınırları; `lib/features/<feature>/{data,domain,application,presentation}`: feature katmanları; `lib/shared/widgets`: ortak UI. Firebase sorguları ekranlara konmamalıdır.

## Kod adlandırma dili

Yeni sınıf, değişken, metot, provider, test ve kaynak dosya adlarını Türkçe yaz. İngilizce gelen istek ve promptları da bu kurala göre uygula. **Klasör adları İngilizce kalır.** Flutter/Firebase API adları, `main()` giriş noktası, paket isimleri ve Firebase koleksiyon/yol sözleşmeleri araç uyumluluğu için korunur. Türkçe ASCII yazımı kullan (`UygulamaDugmesi`, `baglantilariDogrula`).
