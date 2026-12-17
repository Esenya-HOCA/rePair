# Modül 05 – Onarım Talepleri ve Görseller

## Modül amacı
Arıza ihtiyacını yetkili servis/teknisyenlere görünür, güvenli ve izlenebilir iş kaydı olarak açmak.
## Fonksiyonel gereksinimler
FR-016–FR-020.
## Kullanılacak veri modelleri
`RepairRequest`, `RepairImage`; request status state machine: OPEN → OFFER_ACCEPTED → IN_PROGRESS → COMPLETED; OPEN → CANCELLED.
## Koleksiyonlar
`repair_requests`, `repair_images`, `products`, `repair_events`, `audit_logs`.
## Ekranlar
SCR-08 sihirbaz, SCR-09 talep detayı/teklif, SCR-10 keşif, SCR-13 takip.
## İş kuralları
BR-002/003/004/005/007/011/012. Yalnız sahibi ürün; talep açılışında sahiplik/kategori uyumu tekrar doğrulanır. Teklif sonrası müşteri açıklaması salt okunur; iptal geçişi koşulludur.
## Backend işlemleri
`createRepairRequest`, `cancelRepairRequest`, `finalizeRepairImage`; bildirim/outbox trigger. Upload finalize öncesi talep sahibi ve metadata kontrolü.
## Authentication ve Authorization
Customer kendi talebi; teknisyen uygun açık talep veya teklif verdiği talep; servis tarafı yalnız kendi servis/atanmış işi; admin auditli read.
## Validasyon
Başlık 5–100; açıklama 20–3000; ürün aktif; kategori/marka ürünle uyumlu; görsel 5 adet/10MB önerisi, jpeg/png/webp; limit karara bağlı.
## Hata yönetimi
Kısmi yüklemelerde orphan temizliği; tekrar gönderimde idempotency key; bağlantı kesilince taslak yerel kalabilir fakat gönderildi denmez.
## Diğer modüllerle ilişkiler
Products, Catalog, Services/Techs, Offers, Appointments, Tracking, Messages, Notifications.
## Test senaryoları
T-REQ-01 own product create; 02 foreign product rejected; 03 invalid state edit denied; 04 upload other request denied; 05 MIME/size limit; 06 idempotent create; 07 authorized technician discovery only.
## Kodlama standartları
Dosya ismi kullanıcı girdisi değildir; path random UID; upload progress ve cancel; domain state enum açık geçiş tablosu.
