# Modül 09 – Onarım Takibi, Servis Geçmişi ve Garanti

## Modül amacı
Onarım yaşam döngüsünü zaman çizgisiyle göstermek ve tamamlanmış işleri/garantileri saklamak.
## Fonksiyonel gereksinimler
FR-032–FR-035.
## Kullanılacak veri modelleri
`RepairEvent`, `ServiceHistory`, `Warranty`; state transition policy.
## Koleksiyonlar
`repair_events`, `repair_requests`, `service_history`, `warranties`, `audit_logs`.
## Ekranlar
SCR-13 takip; SCR-15 geçmiş/garanti; SCR-09 detay.
## İş kuralları
BR-007/008/012. Event append-only; event ve request projection atomik; COMPLETED yalnız izinli önceki durumdan; service_history bir kez backend üretir; warranty end > start.
## Backend işlemleri
`advanceRepairStage`; completion trigger/history; warranty create/verify callable; tekrar çalışmaya dayanıklı.
## Authentication ve Authorization
Talep tarafları event okur; atanmış tech/manager izinli geçiş yapar; müşteri geçmişi yalnız kendi UID; warranty owner scope.
## Validasyon
Geçiş tablosu; not uzunluğu; warranty belge path doğrulama; maliyet minor unit.
## Hata yönetimi
Eski durum sürümüyle gelen geçiş reddedilir; zaman çizgisi retry/pagination; projection onarımı admin auditli.
## Diğer modüllerle ilişkiler
Requests, Appointments, Offers, Products, Reviews, Notifications.
## Test senaryoları
T-TRACK-01 allowed transition; 02 illegal transition; 03 actor/time immutable; 04 completion creates one history; 05 cross-customer history denied; 06 warranty date/path validation.
## Kodlama standartları
Event DTO immutable; projection ayrı repository; UI event time locale formatlar, UTC mutasyona uğratmaz.
