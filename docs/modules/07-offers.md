# Modül 07 – Onarım Teklifleri

## Modül amacı
Uygun teknisyen tekliflerini güvenli biçimde oluşturmak ve müşteriye tek bir kazanan seçtirmek.
## Fonksiyonel gereksinimler
FR-025–FR-028.
## Kullanılacak veri modelleri
`RepairOffer(requestId,customerId,technicianId,serviceId,amountMinor,currency,validUntil,status)`.
## Koleksiyonlar
`repair_offers`, `repair_requests`, `technicians`, `technician_skills`, `audit_logs`, `notification_outbox`.
## Ekranlar
SCR-09 teklif listesi/detay; SCR-11 teklif formu.
## İş kuralları
BR-003–005/011. `amountMinor >= 0`; currency talep/market konfigürasyonuyla eşleşir; bir teknisyen-talep çifti için tek aktif teklif; kabul yalnız OPEN talepte ve geçerli teklif üzerinde.
## Backend işlemleri
`submitOffer`, `withdrawOffer`, `acceptOffer` transaction. Kabul talebi kilitler, kazanan ve reddedilenleri günceller, assignment/event/audit/outbox yazar. İdempotency key ve sonuç tekrar dönüşü.
## Authentication ve Authorization
Teknisyen aktif/verified, ilgili servis ve skill; teklifleri müşteri yalnız kendi request'inde okur; rakip teklifler diğer teknisyenlere gizli.
## Validasyon
Fiyat, açıklama 10–1000, validUntil sınırları; stale request version/state reddedilir.
## Hata yönetimi
Yarışta `ALREADY_ACCEPTED` ve güncel kazanan; retry aynı idempotency key ile; bildirim hatası kabulü bozmaz.
## Diğer modüllerle ilişkiler
Requests, Services/Techs, Appointments, Tracking, Notifications, Audit.
## Test senaryoları
T-OFF-01 authorized submit; 02 unauthorized skill denied; 03 one active per tech; 04 concurrent accepts exactly one success; 05 other offers rejected; 06 expired/withdrawn cannot accept.
## Kodlama standartları
Fiyat double değil minor-unit int; status enum; callable response typed; transaction dışında ön kontrol güvenlik garantisi sayılmaz.
