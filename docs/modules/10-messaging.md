# Modül 10 – İşe Bağlı Mesajlaşma

## Modül amacı
Onarım bağlamında yalnızca ilgili tarafların yazılı iletişimini sağlamak.
## Fonksiyonel gereksinimler
FR-036–FR-037.
## Kullanılacak veri modelleri
`Message(id,repairRequestId,senderId,senderRole,body,attachmentPaths,createdAt,editedAt,deletedAt)`.
## Koleksiyonlar
`messages`, `repair_requests`, `users`, `notifications`.
## Ekranlar
SCR-14 mesajlaşma, SCR-09 talep detayı.
## İş kuralları
Sadece müşteri + atanmış tech + ilgili manager; teklif aşamasında mesaj açılması kararı; mesaj append-only önerilir; içerik/ek dosya boyutu sınırı.
## Backend işlemleri
`sendMessage` callable veya scoped rules; participant kontrolü; bildirim outbox. Abuse throttling ve audit metadata, mesaj gövdesini audit'e koymama.
## Authentication ve Authorization
Her mesajda request participant doğrulanır; şikâyet incelemesinde admin erişimi gerekçe/audit ile.
## Validasyon
Metin trim, 1–4000 karakter; boş gövde yalnız ek varsa; attachment path same request prefix.
## Hata yönetimi
Gönderim pending/failed/retry açık; duplicate idempotency; cursor pagination; bağlantı yokken gönderildi gösterilmez.
## Diğer modüllerle ilişkiler
Requests, Users, Notifications, Complaints.
## Test senaryoları
T-MSG-01 participant send/read; 02 unrelated user denied; 03 cross-request attachment denied; 04 idempotent retry; 05 pagination ordering.
## Kodlama standartları
Mesaj gövdesini debug loglama; stream pagination; user-generated content safe render.
