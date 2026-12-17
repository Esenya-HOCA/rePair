# Modül 06 – Servis Sağlayıcıları, Teknisyenler ve Beceriler

## Modül amacı
Hizmet kapsamını, servis üyeliğini ve teknisyen doğrulanmış uzmanlığını sunmak.
## Fonksiyonel gereksinimler
FR-021–FR-024.
## Kullanılacak veri modelleri
`ServiceProvider`, `Technician`, `TechnicianSkill`, role membership.
## Koleksiyonlar
`service_providers`, `technicians`, `technician_skills`, `role_requests`, `product_categories`, `brands`.
## Ekranlar
SCR-10 servis keşif/detay; SCR-18 teknisyen profil/beceri; SCR-19 manager servis/ekip; SCR-20 doğrulama.
## İş kuralları
BR-003/010/011. Manager yalnız kendi serviceId; teknisyen bir aktif servis üyeliği varsayımı; VERIFIED ve aktif beceri olmadan teklif veremez. Rating aggregate istemci yazamaz.
## Backend işlemleri
Servis başvuru/onay, membership, beceri doğrulama callable; keşif sorguları aktif ve kategori/marka filtreli.
## Authentication ve Authorization
Customer signed-in read; technician kendi profil; manager kendi servisi ve üyeleri; admin onay/denetim.
## Validasyon
Servis iletişim/bölge; category/brand ID varlığı; çalışma saatleri ve beceri enum; doğrulama dosyası özel Storage path.
## Hata yönetimi
Onay bekleyen veya pasif servis açık mesajla read-only; erişimi kaybolan manager route'dan çıkarılır.
## Diğer modüllerle ilişkiler
Role, Catalog, Requests, Offers, Appointments, Reviews.
## Test senaryoları
T-SVC-01 manager own CRUD; 02 other service access denied; 03 unverified tech offer denied; 04 disabled skill excluded; 05 customer cannot alter rating/verification.
## Kodlama standartları
Service-scoped repository query; membership provider cache invalidation; address PII yalnız gereken ekranda.
