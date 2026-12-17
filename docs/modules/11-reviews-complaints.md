# Modül 11 – Değerlendirme ve Şikâyetler

## Modül amacı
Tamamlanmış iş deneyimini puanlama ve sorunları moderasyona iletme.
## Fonksiyonel gereksinimler
FR-038–FR-040.
## Kullanılacak veri modelleri
`Review`, `Complaint`, moderation status.
## Koleksiyonlar
`reviews`, `complaints`, `repair_requests`, `service_providers`, `technicians`, `audit_logs`.
## Ekranlar
SCR-16 form/durum; SCR-09/13 değerlendirme bağlantısı; SCR-20 moderation.
## İş kuralları
BR-008. Bir review per completed request; 1–5 yıldız; comment limit; user only own job; reporter reads own complaint, admin manages queue.
## Backend işlemleri
`createReview` transaction uniqueness + completion check; aggregate projection; `submitComplaint`, `resolveComplaint` admin callable and audit.
## Authentication ו Authorization
Customer owns completed request; manager/technician only own target response; admin moderation logged.
## Validasyon
Rating 1–5; comment 0–2000; reason enum; description 20–3000.
## Hata yönetimi
Duplicate review mevcut kaydı gösterir; rapor gönderimi idempotent.
## Diğer modüllerle ilişkiler
Tracking/History, Services, Technicians, Notifications, Audit.
## Test senaryoları
T-REV-01 incomplete request denied; 02 own completed review succeeds; 03 duplicate denied; 04 rating boundary; 05 complaint isolation and audited resolution.
## Kodlama standartları
Rating aggregate client write denied; user content safe render; moderation status enum.
