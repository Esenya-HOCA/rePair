# Arayüz tasarımı ve ekran sözleşmesi

Android öncelikli Material 3 tasarımı kullanılır. Aşağıdaki ekran kataloğu
hedef tasarımı tanımlar. Katalog keşfi dışındaki ekranlar henüz uygulanmamıştır.
Flutter ikon adları `Icons` sınıfına aittir.

## Renkler

| Kullanım | Renk | Durum |
|---|---|---|
| Ana renk, ana eylem | `#176B5B` | Tema içinde |
| İkincil renk | `#4F7C73` | Tema içinde |
| Vurgu | `#F1A85B` | Tema sabiti, sınırlı vurgu için |
| Sayfa arka planı | `#F7F8F5` | Tema içinde |
| Kart ve giriş yüzeyi | `#FFFFFF` | Tema içinde |
| Hata | `#B3261E` | Tema içinde |
| Giriş kenarlığı | `#D7DED9` | Tema içinde |
| Ana renk üzeri metin | ColorScheme.onPrimary | Tema renk şemasından |
| Başarılı durum | `#176B5B` | Hedef |
| Bekleme durumu | `#F1A85B` | Hedef |

Renk tek başına durum belirtmez. Her durum için metin ve uygun ikon da gösterilir.
Tema dışı bileşenlerde renkler merkezi tema sabitlerinden alınmalıdır.

## Yerleşim ve bileşenler

- Sayfa iç boşluğu 20 dp, kart iç boşluğu 16 dp, bölümler arası boşluk 24–28 dp.
- Form kenarlığı 14 dp, ana tanıtım kartı köşesi 24 dp.
- Dokunma alanları en az 48 × 48 dp hedefler. İkon düğmelerine açıklayıcı
  tooltip ve erişilebilirlik etiketi eklenir.
- Başlıklar Material metin stillerini kullanır. Ana tanıtım başlığı
  `headlineMedium`, bölüm başlığı `titleLarge`, içerik `bodyMedium` kullanır.
- 600 dp altında tek kolon kullanılır. İçerik genişliği keşif ana ekranında
  960 dp, listede 900 dp, detayda 700 dp ile sınırlanır.
- 600–840 dp aralığında geniş içerik için iki kolon hedeflenir. 840 dp üzerinde
  yan gezinme hedeflenir. Bu iki düzen henüz uygulanmamıştır.
- Form alanları etiketli olmalıdır. Hata mesajı alan altında görünür.
  Kaydetme sürerken tekrar gönderim engellenir.

## Ekran kataloğu

| Ekran | İkon | Davranış ve durum |
|---|---|---|
| Açılış | `handyman_outlined` | Başlangıç durumu gösterilir, uygun giriş akışına geçilir. |
| Giriş | `login` | E-posta ve parola alanları, giriş ve kayıt bağlantısı. |
| Kayıt | `person_add_outlined` | Ad, e-posta ve parola alanları, alan hataları. |
| Parola yenileme | `lock_reset` | E-posta formu ve sonuç mesajı. |
| Ana sayfa | `home_outlined` | Kısa özet ve ilgili bölümlere geçiş. |
| Kategoriler | `category_outlined` | Arama, liste, ayrıntı ve yenileme. Uygulandı. |
| Markalar | `sell_outlined` | Arama, liste, ayrıntı ve yenileme. Uygulandı. |
| Servisler | `home_repair_service_outlined` | Servis adı ve puan özeti, ayrıntıya geçiş. Uygulandı. |
| Katalog ayrıntısı | `chevron_right` | Seçilen kaydın adı, açıklaması ve mevcut ayrıntıları. Uygulandı. |
| Ürünler | `devices_other_outlined` | Ürün listesi, arama ve yeni ürün eylemi. |
| Ürün formu | `edit_outlined` | Kategori, marka, model ve tarih alanları. |
| Talep oluşturma | `build_outlined` | Başlık ve açıklama taslak formu ile yerel özet uygulanmıştır. Ürün seçimi, görseller ve sunucuya gönderim beklemektedir. |
| Talep ayrıntısı | `description_outlined` | Durum, ürün ve teklif kartları. |
| Teklif formu | `request_quote_outlined` | Tutar, açıklama ve geçerlilik süresi. |
| Randevu | `calendar_month_outlined` | Tarih, saat ve süre seçimi. |
| Onarım takibi | `timeline_outlined` | Zamana göre aşama listesi. |
| Mesajlaşma | `chat_bubble_outline` | Mesaj listesi ve gönderme alanı. |
| Geçmiş | `history_outlined` | Tamamlanan iş listesi ve ayrıntı. |
| Garanti | `verified_outlined` | Başlangıç, bitiş ve durum. |
| Değerlendirme | `star_outline` | 1–5 puan ve yorum alanı. |
| Şikâyet | `report_outlined` | Neden, açıklama ve gönderim sonucu. |
| Bildirimler | `notifications_outlined` | Okundu durumu ve ilgili kayda geçiş. |
| Teknisyen işleri | `engineering_outlined` | İş kuyruğu ve beceri özeti. |
| Servis yönetimi | `business_outlined` | Servis, ekip ve iş listeleri. |
| Yönetim | `admin_panel_settings_outlined` | Yönetim bölümlerine geçiş. |

## Etkileşim durumları

- Yükleme sırasında ortalanmış `CircularProgressIndicator` gösterilir.
- Hata durumunda kısa Türkçe açıklama ve yeniden deneme eylemi görünür.
- Boş listede bağlama uygun açıklama gösterilir. Arama sonucu boşsa arama
  ifadesini değiştirme önerilir.
- Liste kartında başlık, varsa açıklama ve `chevron_right` bulunur.
- Arama alanında `search` ikonu ve görünür etiket bulunur.
- Form başarı mesajı kayıt sonucu alındıktan sonra gösterilir. Başarısız
  gönderimde kullanıcının girdisi korunur.
