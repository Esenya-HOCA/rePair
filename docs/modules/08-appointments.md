# Modül 08 – Randevu Yönetimi

## Modül amacı
Kabul edilmiş onarım için tarafların uygun zamanını tekil slot rezervasyonuyla belirlemek.
## Fonksiyonel gereksinimler
FR-029–FR-031.
## Kullanılacak veri modelleri
`Appointment`, `AppointmentSlot`; UTC start/end, status, technicianId, requestId.
## Koleksiyonlar
`appointments`, `appointment_slots`, `repair_requests`, `repair_events`, `audit_logs`.
## Ekranlar
SCR-12 takvim/slot seçimi; SCR-09 randevu durumu; SCR-19 servis takvimi.
## İş kuralları
BR-006/011. Kabul edilen teklif olmadan onay yok; start < end; geçmiş slot yok; transaction tüm slot anahtarlarını rezerve eder; iptal slotu serbest bırakır. Granülerlik/tampon kararı OPEN-05.
## Backend işlemleri
`scheduleAppointment`, `confirmAppointment`, `rescheduleAppointment`, `cancelAppointment` callable transaction; slot key deterministic; cleanup expiry.
## Authentication ve Authorization
Customer kendi request; assigned technician; ilgili manager kendi servis kapsamı. Admin istisna auditli.
## Validasyon
Çalışma saatleri, timezone input'u IANA zone olarak çözülüp UTC saklanır; süre izinli aralık; çakışma tampon dâhil.
## Hata yönetimi
Slot yarışında alternatif saatleri yenile; timeout sonrası callable idempotent sorgula; timezone anlaşılır göster.
## Diğer modüllerle ilişkiler
Offers, Services/Techs, Tracking, Notifications.
## Test senaryoları
T-APT-01 uygun slot; 02 eşzamanlı aynı slot tek rezervasyon; 03 bitiş-başlangıç sınırı; 04 buffer overlap red; 05 unauthorized reschedule denied.
## Kodlama standartları
Saat aralığı tek domain value object; lokal saat metni backend'e gönderilmeden zone ile parse edilir.
