# Modül 02 – Kullanıcı Profili ve Hesap Yaşam Döngüsü

## Modül amacı
Profil verisini ve hesap durumunu sahiplik ve rol sınırları içinde yönetmek.
## Fonksiyonel gereksinimler
FR-002, FR-006, FR-007, FR-008.
## Kullanılacak veri modelleri
`UserProfile`, `AccountStatus`; rol ve servis üyeliği salt okunur profil görünümüdür.
## Koleksiyonlar
`users`, `role_requests`, `audit_logs`.
## Ekranlar
SCR-05 profil/ana sayfa girişi, SCR-18 teknisyen profili, SCR-19 yönetici profili, SCR-20 kullanıcı yönetimi.
## İş kuralları
BR-009/010/011. Kullanıcı yalnız profil allowlist alanlarını düzenler; servis yöneticisi kullanıcı rolünü doğrudan değiştiremez. Hesap silme isteği ilişkili kayıtları silmez.
## Backend işlemleri
Profil güncellemesi güvenli alanlarla Rules veya callable üzerinden; hesap kapatma isteği callable; admin durum değişimi audit'li.
## Authentication ve Authorization
Kullanıcı yalnız `uid == auth.uid`; admin okuma sınırlı ve auditli. Manager yalnız kendi servis üyelerini yönetim ekranında görür.
## Validasyon
Ad 2–80 karakter; telefon E.164 normalizasyonu; avatar doğrulanmış Storage path; hassas alanlar allowlist dışı.
## Hata yönetimi
Çakışan profil güncellemesinde son güncelleme zamanı kontrolü; yükleme başarısızsa eski fotoğraf korunur.
## Diğer modüllerle ilişkiler
Auth/roles, service/technician, offers, audit.
## Test senaryoları
T-USER-01 kendi profil CRUD; 02 başka UID yazma reddi; 03 role/status değişim reddi; 04 hesap devre dışı sonrası erişim; 05 avatar yetkisiz path reddi.
## Kodlama standartları
DTO'da hassas alanları ayrı tut; profile formu rol alanı üretmez; değişiklikler optimistic ise rollback uygula.
