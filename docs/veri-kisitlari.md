# Veri modeli kısıtları

Bu belge [veri modeli sözlüğünü](data-model.md) tamamlar. Aşağıdaki sayısal sınırlar
MVP için önerilen ürün kararlarıdır. Henüz tüm koleksiyonlarda uygulanmış değildir.
Alan adları Firestore sözleşmesine aittir. `!` zorunlu, `?` isteğe bağlı alanı gösterir.
Metinler baş ve sondaki boşluklar temizlendikten sonra ölçülür. Boş isteğe bağlı
metinler `null` olarak saklanır. Kimlikler boş olamaz ve var olan belgeyi göstermelidir.

## Ortak kurallar

- `createdAt` oluşturulma zamanı, `updatedAt` son değişiklik zamanıdır. UTC
  zaman damgası kullanılır. Ekranda cihazın yerel saatine dönüştürülür.
- Tarih alanları takvim gününü ifade ediyorsa gün hassasiyetinde değerlendirilir.
  Randevu ve olay zamanları saat ve dakika içerir.
- Para tutarı kuruş cinsinden tam sayıdır. MVP para birimi TRY olarak belirlenmiştir.
  Ondalık kullanıcı girdisi kayıpsız kuruşa dönüştürülür.
- İlişkili kayıtlar fiziksel olarak silinmez. Arşivleme geçmiş kayıtların bağlarını
  korur. Oluşturma ve güncelleme işlemlerinde ilişki tutarlılığı kontrol edilir.
- Liste alanlarında tekrar eden kimlikler bulunmaz. Serbest metinler düz metin
  olarak gösterilir. Kullanıcı girdisi HTML olarak yorumlanmaz.
- Alan sınırları kullanıcı deneyimi için formda gösterilir. Veri kaydı sırasında
  aynı iş kuralları merkezi tarafta da değerlendirilmelidir.

## Koleksiyon sözlüğü

| Koleksiyon | Alan kısıtları ve ilişkiler |
|---|---|
| `users` | `uid` belge kimliğiyle eşleşir. `email` geçerli e-posta biçiminde ve en çok 254 karakterdir. `displayName` 2–80 karakterdir. `phone` varsa ülke kodu içeren telefon numarasıdır. `photoUrl` isteğe bağlıdır. `role` CUSTOMER, TECHNICIAN, SERVICE_MANAGER veya PLATFORM_ADMIN; `accountStatus` PENDING, ACTIVE veya SUSPENDED; `emailVerified` boolean. |
| `role_requests` | `userId` users kaydına bağlanır. `requestedRole` tanımlı rol değeridir. `serviceId` servis talebinde zorunludur. `status` PENDING, APPROVED veya REJECTED. `reviewedBy` ve `reviewedAt` sonuçlandırılınca birlikte bulunur. `note` en çok 1000 karakter. |
| `product_categories` | `name` 2–80 karakter, `slug` 2–80 küçük harf, rakam ve tire içerir ve tekildir. `parentId` varsa başka kategoriye bağlanır; döngü oluşturamaz. `iconKey` tanımlı ikon listesinden seçilir. `sortOrder` 0–9999, `isActive` boolean. |
| `brands` | `name` 2–80 karakter. `normalizedName` arama için normalize edilmiş addır. `categoryIds` en az bir mevcut kategori içerir. `logoPath` isteğe bağlı, `isActive` boolean. Aynı normalize adla yinelenen kayıt oluşturulmaz. |
| `products` | `ownerId` users, `categoryId` categories, `brandId` brands kaydına bağlanır. Marka kategoriyle uyumlu olmalıdır. `model` 1–100, `nickname` en çok 60, `serialNumber` en çok 80 karakterdir. `purchaseDate` gelecekte olamaz. `warrantyEnd` satın alma gününden önce olamaz. `warrantyStatus` UNKNOWN, ACTIVE veya EXPIRED. `archivedAt` varsa yeni talepte seçilemez. |
| `service_providers` | `managerId` users kaydına bağlanır. `name` 2–120, `description` en çok 2000, `phone` isteğe bağlıdır. `address` ve `serviceArea` yapılandırılmış alanlardır. `categoryIds` ve `brandIds` mevcut kayıtlardan oluşur. `ratingAverage` 0–5, `ratingCount` sıfır veya pozitif tam sayıdır. `isVerified` ve `isActive` boolean. |
| `technicians` | `userId` users ve `serviceId` service_providers kaydına bağlanır. `bio` en çok 1000 karakter. `verificationStatus` PENDING, VERIFIED veya REJECTED. Beceri listeleri mevcut kategori ve markalara bağlanır. `workingHours` başlangıç bitiş aralıkları çakışmaz. `ratingAverage` 0–5. |
| `technician_skills` | `technicianId`, `categoryId` mevcut kayıtlara bağlanır. `brandId` varsa kategoriyle uyumludur. `level` BASIC, INTERMEDIATE veya EXPERT. `verifiedBy` doğrulayan kullanıcıyı gösterir. Aynı teknisyen, kategori ve marka birleşimi tekildir. |
| `repair_requests` | `customerId` ve `productId` ilişkili olmalıdır. `categoryId` ve `brandId` üründen türetilir. `title` 5–100, `description` 20–3000 karakter. `symptomCodes` en çok 10 tanımlı kod içerir. `status` OPEN, OFFER_ACCEPTED, IN_PROGRESS, COMPLETED veya CANCELLED. `offerCount` negatif olamaz. Kabul sonrası atanan servis, teknisyen ve teklif kimlikleri birlikte bulunur. |
| `repair_images` | `repairRequestId` mevcut talebe bağlanır. `storagePath` boş olamaz. `contentType` image/jpeg, image/png veya image/webp. `sizeBytes` 1–10485760. Talep başına en çok 5 görsel. `width` ve `height` varsa pozitif tam sayı. `status` PENDING, READY veya REJECTED. |
| `repair_offers` | Talep, müşteri, teknisyen ve servis kimlikleri ilişkili olmalıdır. `amountMinor` 1–100000000, `currency` TRY. `description` 10–2000 karakter. `validUntil` oluşturulma zamanından sonra olmalıdır. `status` ACTIVE, ACCEPTED, REJECTED, WITHDRAWN veya EXPIRED. Talep başına en çok bir kabul edilmiş teklif bulunur. |
| `appointments` | Talep, müşteri, teknisyen ve servis kimlikleri kabul edilen teklifle eşleşir. `startAt` gelecekte, `endAt` başlangıçtan sonra olmalıdır. MVP süreleri 30–240 dakika ve 15 dakikanın katıdır. `status` PROPOSED, CONFIRMED, CANCELLED veya COMPLETED. `cancelReason` en çok 500 karakter. |
| `appointment_slots` | `slotKey` teknisyen ve 15 dakikalık zaman dilimi birleşiminden oluşur ve tekildir. `appointmentId` randevuya bağlanır. `endAt` başlangıçtan sonra gelir. `status` HELD, BOOKED veya RELEASED. HELD için `expiresAt` zorunludur. Randevular arasında 30 dakika tampon önerilir. |
| `repair_events` | `repairRequestId` mevcut talebe bağlanır. `fromStage` ilk olayda boş olabilir. `toStage` tanımlı aşamadır. `actorId`, `actorRole`, `occurredAt` zorunludur. `note` en çok 1000 karakter. `visibility` PARTICIPANTS veya INTERNAL. Olaylar sonradan değiştirilmez. |
| `service_history` | `repairRequestId` tamamlanmış talebe bağlanır ve tekildir. Müşteri, ürün, servis ve teknisyen ilişkileri aynı işi göstermelidir. `completedAt` zorunlu, `summary` 10–3000 karakter. `costMinor` varsa negatif olamaz ve `currency` ile birlikte bulunur. |
| `warranties` | `customerId` ve `productId` ilişkili olmalıdır. `repairRequestId` onarım garantisinde zorunludur. `kind` MANUFACTURER veya REPAIR. `endAt` başlangıçtan önce olamaz. `status` UNVERIFIED, ACTIVE, EXPIRED veya VOID. |
| `messages` | `repairRequestId` mevcut işe bağlanır. `senderId`, `senderRole`, `createdAt` zorunludur. `body` 1–2000 karakter. MVP'de ek dosyalar kapalıdır. `editedAt` ve `deletedAt` ilerideki ürün kararı için ayrılmıştır. |
| `reviews` | Tamamlanmış iş başına bir kayıt. `rating` 1–5 tam sayı, `comment` ve `response` en çok 2000 karakter. Servis ve teknisyen kimlikleri iş kaydıyla eşleşir. `moderationStatus` VISIBLE, FLAGGED veya HIDDEN. |
| `complaints` | `reporterId` users kaydına bağlanır. `targetType` USER, SERVICE, REVIEW veya OTHER. `reasonCode` tanımlı nedenlerden biridir. `description` 20–3000 karakter. `status` OPEN, IN_REVIEW, RESOLVED veya REJECTED. Sonuçlandırmada `resolution` en çok 2000 karakterdir. |
| `notifications` | `userId` users kaydına bağlanır. `title` 1–100, `body` 1–1000 karakter. `type` tanımlı olay türüdür. `entityType` ve `entityId` birlikte bulunur. `isRead` boolean; okunmuş kayıtta `readAt` bulunur. |
| `notification_outbox` | `eventKey` olay ve alıcı için tekildir. `recipientId` kullanıcıya bağlanır. `payload` bildirim içeriğidir. `status` PENDING, SENT veya FAILED. `attempts` sıfır veya pozitif tam sayı, `nextAttemptAt` varsa geçerli zaman damgası. |
| `audit_logs` | `actorId`, `actorRole`, `action`, `resourceType`, `resourceId`, `occurredAt` zorunludur. `result` SUCCESS, DENIED veya FAILURE. `before` ve `after` yalnız gerekli iş alanlarını içerir. `correlationId` ilişkili işlemleri birleştirir. |

## Durum ve hata davranışı

Talep için OPEN → OFFER_ACCEPTED → IN_PROGRESS → COMPLETED sırası izlenir.
OPEN durumundan CANCELLED durumuna geçilebilir. Tamamlanmış veya iptal edilmiş
talep tekrar açılmaz. Teklif kabulünde diğer aktif teklifler reddedilir.
Birbiriyle ilişkili değişiklikler birlikte tamamlanmalıdır.

Form hataları ilgili alanın altında gösterilir. Kayıt başarısızsa form girdileri
korunur. Ağ bağlantısı kesildiğinde başarılı kayıt mesajı gösterilmez. Çakışma
durumunda kullanıcı güncel kaydı yeniden yükleyebilir.

## Kabul örnekleri

| Girdi | Beklenen sonuç |
|---|---|
| Talep başlığı 4 karakter | Alan hatası |
| Talep açıklaması 3001 karakter | Alan hatası |
| Garanti bitişi satın alma öncesinde | Alan hatası |
| Aynı işe ikinci değerlendirme | Yinelenen kayıt reddedilir |
| Randevu bitişi başlangıçtan önce | İşlem reddedilir |
| 11 MiB görsel | Dosya sınırı hatası |
