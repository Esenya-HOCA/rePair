# RePair – Proje Tanım Dokümanı (PDD)

## Ayrıntılı tasarım belgeleri

- [Veri modeli sözlüğü](data-model.md)
- [Alan sınırları ve ilişki kısıtları](veri-kisitlari.md)
- [Renkler, ikonlar ve ekran davranışları](arayuz-tasarimi.md)
- [Gereksinim izlenebilirliği](traceability.md)

**Sürüm:** 0.1 · **Durum:** Taslak, gereksinim doğrulaması bekliyor · **Kapsam:** Android mobil uygulama ve Firebase backend

## 1. Proje özeti

RePair; müşterilerin ürünlerini kaydedip arıza talepleri açtığı, uygun servis/teknisyenlerden teklif aldığı, teklifi kabul edip randevu oluşturduğu ve onarımın durumunu izlediği bir mobil pazar yeri uygulamasıdır. Servis yöneticileri servis ve ekip operasyonlarını yönetir; teknisyenler yetkili oldukları taleplere teklif verip işleri yürütür; platform yöneticileri katalog, kullanıcı, şikâyet ve denetim süreçlerini yönetir.

**Başarı hedefi:** Güvenli rol izolasyonu ile talep → teklif → kabul → randevu → onarım → değerlendirme döngüsünü uçtan uca çalıştıran, 10 günlük geliştirme planına sığan Android MVP.

**MVP önceliği:** P0: Kimlik/rol, katalogda ürün kaydı, talep ve görsel, servis/teknisyen kapsamı, teklif kabulü, randevu, durum takibi, bildirim, servis geçmişi. P1: Mesajlaşma, garanti, değerlendirme, şikâyet ve admin audit görünümü (backend audit baştan zorunlu). P2: Ödeme, harita/konum eşleştirme, canlı sohbet, gelişmiş analitik ve çoklu platform; kapsam dışı/karar bekliyor.

## 2. Kapsam, varsayımlar ve belirsizlikler

İstemci Flutter/Dart Android; Riverpod durum yönetimi, GoRouter navigasyon; Firebase Authentication, Cloud Firestore, Storage, Security Rules ve gerektiğinde Cloud Functions. Zaman damgaları UTC saklanır; arayüz yerel saat diliminde gösterir. Belirtilmedikçe arşivleme (soft delete) tercih edilir. Kimlik doğrulama e-posta/şifre varsayılmıştır.

| ID | Belirsiz karar | Önerilen varsayılan / karar sahibi |
|---|---|---|
| OPEN-01 | Ülke, para birimi, vergi, KVKK/saklama politikası | Türkiye/TL varsayımı; ürün sahibi ve hukuk onayı gerekli |
| OPEN-02 | Giriş, hesap doğrulama ve hesap kurtarma | E-posta/şifre, e-posta doğrulaması; telefon/Google sonraki karar |
| OPEN-03 | Servislerin müşteri tarafından seçilmesi veya otomatik eşleşme | MVP'de kategori/marka/yetki filtreli servis listesi ve teknisyen teklifleri |
| OPEN-04 | Teklif fiyatı, keşif ücreti, para birimi, teklif geçerliliği | Sabit toplam fiyat + açıklama + 72 saat geçerlilik önerisi |
| OPEN-05 | Randevu iptal/yeniden planlama ve çalışma saatleri | Taraf onayı, servis çalışma aralığı ve 30 dk tampon önerisi |
| OPEN-06 | Sohbet moderasyonu, dosya saklama süresi | Yalnızca atanmış iş tarafları; saklama hukuk kararı bekliyor |
| OPEN-07 | Garanti kaynağı ve belge doğrulama | Müşteri beyanı + opsiyonel belge; servis doğrulaması |
| OPEN-08 | Push/e-posta/SMS sağlayıcısı | FCM push; SMS/e-posta maliyet ve izin kararı bekliyor |
| OPEN-09 | Yönetici yetkilendirme ve destek erişimi | Özel admin claim, MFA ve audit; admin kullanıcı oluşturma kapalı |
| OPEN-10 | Çevrimdışı kullanım ve hedef cihaz/Android sürümü | Salt okunur önbellek; yazma çevrimiçi; destek matrisi ürün kararı |
| OPEN-11 | Servis yöneticisi birden fazla servis yönetebilir mi? | MVP'de tek aktif servis üyeliği; şema çokluya genişletilebilir |

Bu kararlar ürün sahibi tarafından doğrulanmadan ödeme, hukuki saklama taahhüdü veya otomatik eşleşme geliştirilmemelidir.

## 3. Roller ve CRUD yetkileri

CRUD tablosundaki harfler: **C** oluştur, **R** oku, **U** güncelle, **D** arşivle/sil. Her işlem nesne kapsamı, ilişki ve durum kurallarıyla ayrıca sınırlandırılır. “Kendi” kullanıcı/servis/atama kapsamını belirtir. Platform admin erişimi audit edilir; admin rolü kullanıcıdan yazılamaz.

| Kaynak | CUSTOMER | TECHNICIAN | SERVICE_MANAGER | PLATFORM_ADMIN |
|---|---|---|---|---|
| Kullanıcı profili | CRU kendi (rol hariç) | CRU kendi (rol hariç) | CRU kendi (rol hariç) | R, sınırlı U; rol/claim kontrollü yönetim |
| Rol/üyelik | — | — | — | CRU kontrollü; D devre dışı bırakma |
| Kategori/marka | R | R | R | CRUD |
| Ürün | CRUD kendi | R atanmış iş bağlamı | R kendi servisi iş bağlamı | R, destek amaçlı U/D auditli |
| Onarım talebi | CRUD kendi, yalnızca teklif yokken düzenleme | R uygun/atanmış talepler | R kendi servisinin teklif/iş kapsamı | R, istisna U durum kontrollü |
| Talep görselleri | CRD kendi talebi | R atanmış/teklif kapsamı | R kendi servisi kapsamı | R auditli |
| Servis/teknisyen profili ve beceri | R | CRU kendi profil/beceri talebi | CRUD kendi servis ve ekip kapsamı | CRUD doğrulama/denetim |
| Teklif | R kendi talebinde; U/D kabul öncesi geri çekme | CRU/D kendi teklifi, yetkili talep | R/U kendi servisi kapsamı; teklif sahibi alanları değişmez | R, auditli durum müdahalesi |
| Randevu | CRU kendi işinde | CRU kendi atanmış işi | CRUD kendi servis işleri | R, auditli istisna |
| Takip aşaması | R kendi talebi | C/U atandığı işte izinli geçişler | R/U kendi servis işi; teknisyen ataması | R, auditli düzeltme |
| Mesaj | CRU kendi iş konuşması | CRU atandığı iş | CRU kendi servis işi (atanma sonrası) | R yalnızca şikâyet inceleme, auditli |
| Garanti/geçmiş | R kendi; garanti kaydı C | R iş kapsamı | CRU kendi servis işinin garanti/geçmişi | R/U auditli |
| Değerlendirme | CRU kendi tamamlanmış işi, tek kayıt | R, yanıt C/U kendi servis/teknisyen değerlendirmesi | R, yanıt C/U kendi servisi | R/moderasyon U, auditli |
| Bildirim | R/U okundu kendi | R/U okundu kendi | R/U okundu kendi | operasyonel bildirim C; R auditli |
| Şikâyet | C, R/U kendi | C, R/U kendi | C, R/U kendi | CRUD atama/çözüm; auditli |
| Audit log | — | — | — | R; üretimi yalnız backend |

**Yetki ilkesi:** UI gizleme güvenlik değildir. Firestore/Storage Rules her erişimi sınar; çoklu belge atomikliği, rol ataması ve kritik durum geçişleri güvenilir callable/trigger fonksiyonlarında tekrar doğrulanır.

## 4. Mimari özet

Flutter katmanları: `presentation` (ekran/widget), `application` (Riverpod controller/use case), `domain` (entity, kurallar, repository sözleşmesi), `data` (Firebase DTO/repository). GoRouter giriş/rol yönlendirmesi yapar; veri yetkisi backend'de kalır. Özellikler modül bazında ayrılır; ortak tasarım sistemi ve hata modeli kullanılır. Hassas admin kimliği custom claim ile verilir; istemci claim yazamaz. Firestore tek kaynak; Storage dosyaları metadata ve referans ile bağlanır. Cloud Functions callable işlemler güvenilir komutlar, trigger'lar türetilmiş bildirim/audit işlerini yürütür.

### 4.1 Önerilen depo dokümantasyon/modül haritası

`docs/modules/` altında 13 modül dokümanı; `docs/prompts/` altında modül başına uygulama prompt'u. Kodlama başlarken her özellik kendi `features/<module>/` katmanında tutulmalı; ortak Firebase erişimi `core/` altından soyutlanmalı. Widget içinde doğrudan Firestore çağrısı yapılmamalı.

## 5. Veri bütünlüğü ve tutarlılık

1. Tüm belge kimlikleri rastgele Firestore ID; referanslar ID string'i olarak saklanır. Ekran listelemeleri için gerekli ad/başlık gibi alanlar kontrollü snapshot olarak kopyalanabilir; canonical kayıtla uzlaştırma tanımlanır.
2. `createdAt`, `updatedAt` server timestamp; kullanıcı ve aktör kimliği backend tarafından doğrulanıp eklenir. İstemci bu alanları kendisi seçemez.
3. Teklif kabulü transaction/callable içinde talep `OPEN` ve süresi geçmemişken tek kazananı belirler; talep `ACCEPTED`, seçilen teklif `ACCEPTED`, diğer aktif teklifler `REJECTED` olur; atama ve ilk audit aynı atomik işlemde yazılır. Büyük teklif sayısında toplu yazma sınırı değerlendirilir; sayfalama/limit önerisi 20 aktif teklif.
4. Randevu çakışması yalnız sorgu + istemci kontrolüyle çözülemez. Callable işlemi teknisyenin zaman dilimi/slot kilidini transaction ile rezerve eder; tek teknisyen için her 15 dakikalık slot belge anahtarını kilitleme veya sabit slot koleksiyonu kullanılır. Saat aralığı çakışması ve tampon sunucu tarafında doğrulanır.
5. Her `repairStage` değişimi tek `repair_events` belgesi olarak append-only yazılır; aktör, rol, önceki/yeni durum, UTC zaman ve opsiyonel not zorunlu. Ana talep `currentStage` projection'ı aynı transaction içinde güncellenir.
6. Değerlendirme oluşturma yalnızca tamamlanmış, ilgili müşteri işinde ve tekil `repairRequestId` için mümkündür. Önerilen unique key `customerId_repairRequestId`; callable tekrar kontrol eder.
7. Talep kapandıktan/teklif geldikten sonra ürün veya talep alanlarının değiştirilmesi kısıtlanır. Silmeler soft delete; ilişkili aktif iş varsa fiziksel silme engellenir.
8. Görsel önce geçici path'e yüklenir, tür/boyut doğrulanır, talep bağlantısı yetkilendirilir ve finalize edilir. Önerilen limit 5 görsel, 10 MB/dosya; istemci tarafında yeniden boyutlama. Kesin limit ürün kararıyla sabitlenir.
9. Mesajlar, teklifler, aşama olayları, audit ve bildirimler oluşturulduktan sonra müşteri/teknisyen tarafından silinemez. Düzeltmeler yeni olay/mesajla yapılır.
10. İstemci saati, istemci rolü, istemci fiyat/teklif kabul sonucu ve bildirim metni otorite kabul edilmez.

## 6. Sorgular ve indeks taslağı

Firestore composite indeksleri aşağıdaki filtre/sıralama birleşimlerine göre dağıtım öncesi üretilecek; gerçek sorgular emülatör ve konsol hata bağlantılarıyla doğrulanmalı.

| Koleksiyon | Filtre/sıralama | Amaç |
|---|---|---|
| `repair_requests` | `customerId ==`, `createdAt desc` | Müşteri talepleri |
| `repair_requests` | `status == OPEN`, `categoryId ==`, `createdAt desc` | Teknisyen uygun talepleri |
| `repair_requests` | `assignedServiceId ==`, `status in (...)`, `updatedAt desc` | Servis iş kuyruğu |
| `repair_offers` | `repairRequestId ==`, `status == ACTIVE`, `createdAt desc` | Talep teklifleri |
| `repair_offers` | `technicianId ==`, `status == ACTIVE`, `createdAt desc` | Teknisyen teklifleri |
| `appointments` | `technicianId ==`, `status in (...)`, `startAt asc` | Takvim ve çakışma adayı |
| `repair_events` | `repairRequestId ==`, `occurredAt asc` | İş zaman çizgisi |
| `messages` | `repairRequestId ==`, `createdAt desc` | İş sohbeti |
| `notifications` | `userId ==`, `isRead == false`, `createdAt desc` | Okunmamışlar |
| `service_providers` | `isActive ==`, `categoryIds array-contains`, `rating desc` | Servis keşfi |
| `technicians` | `serviceId ==`, `isActive ==`, `skillCategoryIds array-contains` | Ekip/uzmanlık |
| `reviews` | `serviceId ==`, `createdAt desc` | Servis puanları |
| `complaints` | `status == OPEN`, `createdAt asc` | Admin inceleme kuyruğu |
| `service_history` | `customerId ==`, `completedAt desc` | Müşteri geçmişi |

Firestore `in`/array filtre sınırları, sıralama eşitliği ve composite index gereksinimleri SDK/proje konfigürasyonu ile tekrar kontrol edilir. Pagination cursor kullanılır; sınırsız dinleyici açılmaz.

## 7. Ekran kataloğu ve navigasyon

Detaylar ilgili modül dokümanlarında. En az 15 ekran gereksinimi karşılanmıştır.

| ID | Ekran | Roller | Başlıca geçiş |
|---|---|---|---|
| SCR-01 | Açılış / oturum yönlendirme | Tümü | giriş veya ana sayfa |
| SCR-02 | Giriş | Tümü | kayıt/şifre sıfırlama |
| SCR-03 | Kayıt ve rol talebi | Tümü | profil |
| SCR-04 | Şifre sıfırlama | Tümü | giriş |
| SCR-05 | Müşteri ana sayfa | Customer | ürünler/talepler |
| SCR-06 | Ürün listesi ve detay | Customer | ürün ekle/talep oluştur |
| SCR-07 | Ürün ekle/düzenle | Customer | ürün detay |
| SCR-08 | Talep oluştur (adım adım) | Customer | görseller/özet/gönder |
| SCR-09 | Talep detay ve teklifler | Customer/Technician/Manager | teklif, kabul, zaman çizgisi |
| SCR-10 | Servis keşif ve detay | Customer | servis/teknisyen profili |
| SCR-11 | Teklif oluştur/düzenle | Technician | talep detayı |
| SCR-12 | Randevu seçimi ve takvim | Customer/Technician/Manager | talep detayı |
| SCR-13 | Onarım takibi/zaman çizgisi | İş tarafları | mesaj/yorum |
| SCR-14 | Mesajlaşma | İş tarafları | talep detayı |
| SCR-15 | Müşteri geçmişi ve garanti | Customer | tamamlanan iş/garanti |
| SCR-16 | Değerlendirme/şikâyet formu | Customer/iş tarafı | detay |
| SCR-17 | Bildirim merkezi | Tümü | ilişkili kayıt |
| SCR-18 | Teknisyen iş kuyruğu/profil/beceriler | Technician | talep/teklif |
| SCR-19 | Servis yönetim paneli/ekip | Manager | servis, ekip, iş |
| SCR-20 | Admin katalog, kullanıcı, şikâyet, audit | Admin | yönetim detayları |

**Akış:** Açılış → Auth → rol ana sayfası. Customer: Ürün → Talep oluştur → Talep/teklifleri incele → Teklif kabul → Randevu → Takip ↔ Mesaj → Tamamlandı → Değerlendirme/geçmiş. Technician: İş kuyruğu → Talep incele → Teklif → (kabul edilirse) randevu → aşama güncelleme ↔ mesaj → tamamla. Manager: Servis panosu → ekip/iş atama ve takip. Admin: yönetim → katalog/kullanıcı/şikâyet/audit.

## 8. UI/UX ve durum standartları

- Android-first Material 3; tema token'ları (renk, tipografi, boşluk, köşe) merkezi. Etkileşim alanı en az 48 dp; metin ölçeklenebilir, TalkBack etiketleri ve kontrast hedefi WCAG AA.
- Genişlik <600 dp: tek kolon, alt gezinme en fazla 5 ana hedef; 600–840 dp: genişletilmiş navigasyon/iki kolon; >840 dp: yan navigasyon ve içerik sınırı 1200 dp. Klavye, inset, yatay yön ve sistem font ölçeği test edilir.
- Formlarda alan düzeyinde anlık doğrulama ve sunucu hatası özeti; kaydetme sırasında tekrar gönderme engeli. Kritik kabul/iptal işlemlerinde onay ve sonuç bildirimi.
- **Loading:** ilk yüklemede skeleton/indikator; eylemde buton spinner ve idempotent istek; sayfa yenilemede içerik korunur.
- **Error:** kullanıcıya eyleme dönük kısa mesaj, yeniden dene; alan hatası forma; izin/oturum hatası kontrollü girişe dönüş; teknik detay log/audit'te, hassas veri yok.
- **Empty:** bağlama uygun açıklama + bir sonraki eylem (ürün ekle, talep ara, ilk teklif vb.).
- **Success:** snackbar/inline onay; durum değişikliği zaman çizgisine yansır; kritik işlem kimliği/sonuç backend'den gelir.
- Offline: cache'ten okuma işareti verilebilir; kritik yazma bağlantı yoksa kuyruğa alındığı izlenimi verilmez, açıkça hata gösterilir.

## 9. Authentication / Authorization

Firebase Auth UID ana kullanıcı kimliği. `users/{uid}` profili istemci tarafından yalnızca güvenli alanlarda düzenlenebilir. `role` ve `serviceId` gibi yetkili alanlar kullanıcı yazımına kapalı. Callable admin iş akışı custom claims verir; token yenilemesi gerekir. Yeni kullanıcı varsayılan olarak `CUSTOMER` veya `PENDING` (karar bekliyor); Technician ve Manager için doğrulama/onay akışı önerilir. Admin MFA ve en az ayrıcalıkla atanır.

Rules: `request.auth != null`, UID sahipliği, özel role claim, servis üyeliği, ilişki kapsamı, alan allowlist'i, değişmez alanlar, tip/durum doğrulaması. Varsayılan ret. Rules sorgu filtresini otomatik daraltmaz; sorgu baştan izinli kapsamla sınırlandırılmalı. Callable işlemler rol ve ilişkiyi Firestore'dan yeniden okuyup doğrular; istemci claim tek başına servis üyeliğini kanıtlamaz. Tüm admin müdahaleleri audit kaydı üretir.

## 10. Güvenlik kuralları taslağı

Bu taslak üretim öncesi emulator testleri ve gerçek veri modeline göre doğrulanmalıdır. Tüm yollar için genel ilke varsayılan ret.

```text
match /users/{uid} {
  allow read: if signedIn() && (request.auth.uid == uid || isAdmin());
  allow create: if signedIn() && request.auth.uid == uid
    && request.resource.data.role == 'CUSTOMER'; // veya PENDING kararı
  allow update: if signedIn() && request.auth.uid == uid
    && request.resource.data.diff(resource.data).affectedKeys()
       .hasOnly(['displayName','photoUrl','phone','updatedAt']);
  allow delete: if false;
}
match /repair_requests/{id} {
  allow read: if signedIn() && (resource.data.customerId == request.auth.uid
    || isAdmin() || isAuthorizedServiceFor(resource.data));
  allow create, update, delete: if false; // kritik komutlar callable üzerinden
}
match /repair_offers/{id} {
  allow read: if signedIn() && (resource.data.customerId == request.auth.uid
    || resource.data.technicianId == request.auth.uid || isAdmin());
  allow write: if false; // callable doğrular
}
match /audit_logs/{id} { allow read: if isAdmin(); allow write: if false; }
```

Yukarıdaki örnek pseudo-rule'dur; helper'lar, diff semantiği, role claim ve ilişki alanları gerçek rules dilinde derlenebilir şekilde uygulanmalıdır. Storage path `repair/{requestId}/{uid}/{fileId}` ile talep ilişkisi doğrulanır; yalnız jpeg/png/webp, limitli boyut, sahibi veya iş ilişkisi olan kullanıcı okur; overwrite/delete politikası net tanımlanır. Admin dışı kullanıcılar Storage metadata/path ile başka talebin medyasına erişemez. Rules içine uygulama tarafından verilen MIME'a güvenilmez; backend/işlem sonrası tarama ve indirme URL sızıntısı riski değerlendirilir.

## 11. Cloud Functions kritik işlemler

| İşlem | Tür | Neden/garanti |
|---|---|---|
| `createRepairRequest` | Callable | Sahiplik, kategori/ürün uyumu, limitler, snapshot ve audit |
| `submitOffer` / `withdrawOffer` | Callable | Teknisyen beceri/servis doğrulama, talep durumu ve fiyat validasyonu |
| `acceptOffer` | Callable + transaction | Tek kazanan, diğer teklifleri geçersiz kılma, atama, audit, bildirim |
| `scheduleAppointment` / `rescheduleAppointment` | Callable + transaction | Slot kilidi, çakışma/tampon ve taraf yetkisi |
| `advanceRepairStage` | Callable + transaction | İzinli state machine, append-only event ve projection |
| `createReview` | Callable | Tamamlanma, sahiplik ve tek değerlendirme doğrulama |
| `setUserRole` / `approveProvider` | Callable admin-only | Claims/rol ve audit |
| `onRepairEvent` / `onOfferAccepted` | Trigger | Bildirim/outbox, tekrar çalışmaya dayanıklılık |
| `finalizeRepairImage` | Callable/trigger | Metadata, ilişki, dosya sınırı ve temizlik |
| `open/resolveComplaint` | Callable | Scope, atama, durum ve audit |

Trigger'lar en az bir kez çalışmaya göre idempotent tasarlanır. Harici bildirim başarısızlığı iş transaction'ını geri almaz; outbox + retry ve son hata takibi gerekir.

## 12. Test stratejisi

- Birim: domain state machine, fiyat/validasyon, rol/policy, slot çakışma fonksiyonları.
- Widget: form doğrulama, durum bileşenleri, erişilebilir etiket ve responsive eşikler.
- Repository/entegrasyon: Firebase Emulator Suite ile Auth/Firestore/Storage/Functions; transaction yarışları ve tekrar çağrı.
- Rules: pozitif ve negatif rol matrisi; sahiplik, servis izolasyonu, alan yükseltme, cross-tenant okuma/yazma, Storage yolu ve boyut/MIME.
- Uçtan uca Android: müşteri kayıt→ürün→talep→teklif kabul→randevu→tamamlama→yorum; teknisyen/manager/admin akışları ve hata durumları.
- Regresyon: pagination, boş/yavaş/ağsız durum, oturum yenileme, izin reddi, büyük font, dar/geniş ekran.
- P0 çıkış kapısı: yetkisiz erişim testlerinin tamamı geçer; kritik akış transaction testi geçer; hiçbir sır/PII loglanmaz.

## 13. On günlük plan

| Gün | Teslimat | Öncelik |
|---|---|---|
| 1 | Bu PDD, açık kararlar, veri/ekran/izlenebilirlik | P0 |
| 2 | Firebase proje/Emulator, tema, router, Auth ve rol onboarding | P0 |
| 3 | Kategori/marka, kullanıcı ve ürün CRUD | P0 |
| 4 | Talep oluşturma, görseller, Storage ve kurallar | P0 |
| 5 | Servis/teknisyen profili, beceriler, talep keşfi | P0 |
| 6 | Teklif yaşam döngüsü ve atomik kabul | P0 |
| 7 | Randevu, çakışma önleme ve takip/audit | P0 |
| 8 | Bildirim, geçmiş, garanti; kritik uçtan uca birleştirme | P0/P1 |
| 9 | Mesaj, değerlendirme, şikâyet ve yönetim yüzeyleri | P1 |
| 10 | Güvenlik/rules regresyonu, erişilebilirlik, hata düzeltme, release candidate | P0 |

10 gün kısıtında P1 kapsamı gerektiğinde sadeleştirilir; kabul, sahiplik, randevu ve audit güvenlik/iş bütünlüğü özellikleri ertelenmez.

## 14. Modül dokümanları ve prompt'lar

Modül tasarımları: [Modül 01 – Kimlik ve roller](modules/01-auth-roles.md), [02 – Profil ve kullanıcı](modules/02-user-management.md), [03 – Katalog](modules/03-catalog.md), [04 – Ürün](modules/04-products.md), [05 – Talep ve medya](modules/05-repair-requests-media.md), [06 – Servis ve teknisyen](modules/06-services-technicians.md), [07 – Teklif](modules/07-offers.md), [08 – Randevu](modules/08-appointments.md), [09 – Takip ve geçmiş](modules/09-tracking-history-warranty.md), [10 – Mesajlaşma](modules/10-messaging.md), [11 – Değerlendirme ve şikâyet](modules/11-reviews-complaints.md), [12 – Bildirim](modules/12-notifications.md), [13 – Audit ve yönetim](modules/13-audit-admin.md).

AI prompt dosyaları [docs/prompts](prompts/) altında modül bazında; her prompt PDD referansı, yetki, validasyon, hata ve test beklentisini içerir.

## 15. İzlenebilirlik matrisi

Test kodları bu PDD'deki test senaryosu tanımlarıdır; uygulama başlayınca otomasyon test kimliklerine bağlanmalıdır.

| Gereksinim | Modül | Ekran | Koleksiyon | Test |
|---|---|---|---|---|
| FR-001..005 | 01 Auth/Role | SCR-01..04 | users | T-AUTH-01..05 |
| FR-006..008 | 02 User | SCR-05, SCR-20 | users, audit_logs | T-USER-01..04 |
| FR-009..011 | 03 Catalog | SCR-05, SCR-20 | product_categories, brands | T-CAT-01..04 |
| FR-012..015 | 04 Products | SCR-06..08 | products | T-PROD-01..05 |
| FR-016..020 | 05 Requests/Media | SCR-08..09 | repair_requests, repair_images | T-REQ-01..07, T-RULE-01..03 |
| FR-021..024 | 06 Services/Techs | SCR-10, SCR-18..20 | service_providers, technicians, technician_skills | T-SVC-01..05 |
| FR-025..028 | 07 Offers | SCR-09, SCR-11 | repair_offers, repair_requests | T-OFF-01..06 |
| FR-029..031 | 08 Appointments | SCR-12 | appointments, appointment_slots | T-APT-01..05 |
| FR-032..035 | 09 Tracking/History/Warranty | SCR-13, SCR-15 | repair_events, service_history, warranties | T-TRACK-01..06 |
| FR-036..037 | 10 Messaging | SCR-14 | messages | T-MSG-01..04 |
| FR-038..040 | 11 Reviews/Complaints | SCR-16 | reviews, complaints | T-REV-01..05 |
| FR-041..042 | 12 Notifications | SCR-17 | notifications, notification_outbox | T-NOTIF-01..03 |
| FR-043..044 | 13 Audit/Admin | SCR-20 | audit_logs | T-AUD-01..04 |
| NFR-001..007 | Cross-cutting | SCR-01..20 | tüm koleksiyonlar | T-NFR-01..10 |
| BR-001..012 | İlgili modüller | SCR-06..16 | products, requests, offers, appointments, events, reviews | T-BR-01..12 |

---

## Ek A. Gereksinim katalogları

### Fonksiyonel gereksinimler

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-001 | Kullanıcı e-posta/şifre ile kayıt, giriş, çıkış ve şifre sıfırlama yapabilmelidir. | P0 |
| FR-002 | Kullanıcı profilini görebilmeli ve izinli kişisel alanlarını güncelleyebilmelidir. | P0 |
| FR-003 | Sistem kullanıcıya izinli rol/üyelik kapsamını atamalı; kullanıcı kendi rolünü değiştirememelidir. | P0 |
| FR-004 | Uygulama oturum ve rol durumuna göre güvenli başlangıç rotasına yönlendirmelidir. | P0 |
| FR-005 | Yetkili yönetici servis/teknisyen üyelik başvurularını onaylayabilmelidir. | P1 |
| FR-006 | Kullanıcı profili ve hesap durumu yetkili kapsamda yönetilebilmelidir. | P0 |
| FR-007 | Kullanıcı hesabı devre dışı bırakma/silme isteği başlatabilmelidir. | P1 |
| FR-008 | Yetkili yönetici kullanıcı/rol değişikliklerini denetleyebilmelidir. | P0 |
| FR-009 | Platform yöneticisi ürün kategorilerini oluşturup, düzenleyip arşivleyebilmelidir. | P0 |
| FR-010 | Platform yöneticisi marka kayıtlarını yönetebilmelidir. | P0 |
| FR-011 | Kategori/marka seçimi ürün ve talep formlarında kullanılmalıdır. | P0 |
| FR-012 | Müşteri kendi ürününü oluşturup görüntüleyip düzenleyip arşivleyebilmelidir. | P0 |
| FR-013 | Ürün marka, kategori, model/seri ve satın alma bilgilerini tutabilmelidir. | P0 |
| FR-014 | Ürün garanti durumu ve kanıt belgesi ilişkilendirilebilmelidir. | P1 |
| FR-015 | Ürün listesi arama, filtre ve sayfalama sunmalıdır. | P1 |
| FR-016 | Müşteri yalnızca kendi ürününe bağlı onarım talebi oluşturabilmelidir. | P0 |
| FR-017 | Talep açıklama, arıza kategorisi, tercih edilen zaman ve görsel içerebilmelidir. | P0 |
| FR-018 | Müşteri talebini teklif gelmeden düzenleyebilmeli veya iptal edebilmelidir. | P0 |
| FR-019 | Yetkili servis/teknisyen talepleri filtreleyerek görebilmelidir. | P0 |
| FR-020 | İlgili taraflar talep detayını ve bağlı görselleri yetkileri ölçüsünde görebilmelidir. | P0 |
| FR-021 | Servis yöneticisi kendi servis profilini ve hizmet bölgelerini yönetebilmelidir. | P0 |
| FR-022 | Teknisyen profilini ve doğrulama bilgilerini yönetebilmelidir. | P0 |
| FR-023 | Teknisyen beceri/kategori/marka yetkinliklerini beyan edebilmelidir. | P0 |
| FR-024 | Müşteri servis ve teknisyen profillerini keşfedebilmelidir. | P1 |
| FR-025 | Yetkili teknisyen uygun açık talebe fiyat, açıklama ve geçerlilik içeren teklif verebilmelidir. | P0 |
| FR-026 | Teknisyen kendi teklifini kabul edilmeden önce güncelleyip geri çekebilmelidir. | P0 |
| FR-027 | Müşteri talep tekliflerini karşılaştırıp yalnız birini kabul edebilmelidir. | P0 |
| FR-028 | Kabulde diğer tekliflerin durumu otomatik geçersizleştirilmelidir. | P0 |
| FR-029 | İş tarafları uygun takvim aralığında randevu önerebilmeli/onaylayabilmelidir. | P0 |
| FR-030 | Sistem teknisyen çakışan randevu ve çalışma dışı slotları engellemelidir. | P0 |
| FR-031 | Yetkili taraflar randevuyu iptal edip yeniden planlama isteyebilmelidir. | P1 |
| FR-032 | Yetkili teknisyen onarım aşamasını ilerletebilmelidir. | P0 |
| FR-033 | Her aşama değişimi zaman, aktör ve not ile geçmişte tutulmalıdır. | P0 |
| FR-034 | Müşteri tamamlanan işten servis geçmişi oluşturup görüntüleyebilmelidir. | P0 |
| FR-035 | Ürün/iş için garanti kaydı ve bitiş tarihi görüntülenip yönetilebilmelidir. | P1 |
| FR-036 | İşin yetkili tarafları talep bağlamında mesaj gönderip okuyabilmelidir. | P1 |
| FR-037 | Mesajlar kronolojik ve sayfalı gösterilmeli; okunmamış sayaç sunulmalıdır. | P1 |
| FR-038 | Müşteri tamamlanmış iş için puan ve yorum bırakabilmelidir. | P1 |
| FR-039 | İş tarafı değerlendirmeye yanıt verebilmeli; admin uygunsuz içeriği inceleyebilmelidir. | P2 |
| FR-040 | Kullanıcı iş/servis hakkında şikâyet oluşturup durumunu izleyebilmelidir. | P1 |
| FR-041 | İlgili olaylarda kullanıcıya uygulama içi bildirim üretilmelidir. | P0 |
| FR-042 | Kullanıcı bildirimlerini okuyup okunmadı durumunu yönetebilmelidir. | P0 |
| FR-043 | Yetkili platform yöneticisi şikâyet, katalog ve kullanıcı yönetim ekranlarına erişebilmelidir. | P1 |
| FR-044 | Kritik işlemler aktör, hedef, eylem, zaman ve sonuç ile audit edilmelidir. | P0 |

### Fonksiyonel olmayan gereksinimler

| ID | Gereksinim | Doğrulama |
|---|---|---|
| NFR-001 | Yetkisiz tüm erişimler varsayılan reddedilmeli; istemci görünürlüğünden bağımsız rules uygulanmalıdır. | Emulator rules matrisi |
| NFR-002 | Kritik çoklu belge değişimleri transaction/idempotent callable ile tutarlı olmalıdır. | Yarış ve tekrar testleri |
| NFR-003 | Ekranlar <600, 600–840, >840 dp genişliklerde kullanılabilir kalmalıdır. | Widget/emülatör ekran testleri |
| NFR-004 | Temel akışlar TalkBack, büyük metin ve WCAG AA kontrast hedefini desteklemelidir. | Erişilebilirlik incelemesi |
| NFR-005 | Liste sorguları limit ve cursor kullanmalı, gereksiz tam koleksiyon okumamalıdır. | Sorgu/code review |
| NFR-006 | Dosya yükleme tür ve boyut sınırlandırmalı; erişim talep kapsamıyla kısıtlanmalıdır. | Storage rules testleri |
| NFR-007 | Ağ/servis hataları yeniden denenebilir, anlaşılır, PII sızdırmayan biçimde yönetilmelidir. | Hata enjeksiyon testleri |
| NFR-008 | UTC zaman damgası ve lokalize sunum tutarlı olmalıdır. | Saat dilimi testleri |
| NFR-009 | Analytics/loglarda parola, token, özel mesaj veya gereksiz PII bulunmamalıdır. | Log incelemesi |
| NFR-010 | Firebase Emulator Suite yerel geliştirme ve güvenlik doğrulaması için kullanılmalıdır. | Kurulum/CI doğrulaması |
| NFR-011 | Modüller repository sınırlarıyla ayrılmalı; UI veri kaynağına doğrudan bağımlı olmamalıdır. | Mimari code review |
| NFR-012 | Oturum tokenı/claim yenilemesi ve hesap devre dışı kalması kontrollü ele alınmalıdır. | Auth entegrasyon testleri |

### İş kuralları

| ID | Kural |
|---|---|
| BR-001 | Müşteri yalnız kendi ürünlerini yönetebilir. |
| BR-002 | Müşteri yalnız kendi ürünleri için talep oluşturabilir. |
| BR-003 | Teknisyen yalnız aktif, doğrulanmış beceri/servis kapsamına uyan açık taleplere teklif verir. |
| BR-004 | Bir talep için yalnız bir teklif kabul edilir; kabul atomik ve tek kazananlıdır. |
| BR-005 | Kabul edilen teklife ait olmayan aktif teklifler geçersiz/reddedilmiş olur. |
| BR-006 | Teknisyen için etkin randevular saat aralığı ve tampon dâhil çakışamaz. |
| BR-007 | Aşama değişimi izinli state machine geçişine uymalı ve aktör/zamanla append-only kaydedilmelidir. |
| BR-008 | Tamamlanmamış iş için değerlendirme oluşturulamaz; iş başına bir müşteri değerlendirmesi vardır. |
| BR-009 | Kullanıcı kendi rolünü/claim'ini değiştiremez. |
| BR-010 | Service Manager yalnız üyesi olduğu servisin kayıtlarını yönetebilir. |
| BR-011 | Backend her kritik yetki ve durum geçişini tekrar doğrular. |
| BR-012 | İlişkili aktif iş, mesaj, teklif ve audit kayıtları fiziksel silinemez; arşivleme politikası uygulanır. |

## Uygulama ve yerel test

Ayrıntılar için [oturum ve rol yönetimi](oturum_uygulamasi.md) belgesine bakın.
Mevcut uygulama tek etkin rol kullanır. Müşteri, teknisyen, servis yöneticisi
ve platform yöneticisi rolleri tanımlıdır. Rol onayı Firestore işlemiyle
kaydedilir ve Firestore kuralları tarafından doğrulanır. Planlanan diğer
modüllerin rol bazlı iş akışları henüz tamamlanmamıştır.

