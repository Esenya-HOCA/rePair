# Modül 13 – Audit Logları ve Platform Yönetimi

## Modül amacı
Kritik yönetim/iş kararlarını izlenebilir kılmak ve admin operasyon ekranlarını sağlamak.
## Fonksiyonel gereksinimler
FR-008, FR-043–FR-044.
## Kullanılacak veri modelleri
`AuditLog(actorId,actorRole,action,resourceType,resourceId,result,occurredAt,correlationId)`.
## Koleksiyonlar
`audit_logs`, `users`, `role_requests`, `product_categories`, `brands`, `complaints`.
## Ekranlar
SCR-20 yönetim paneli, katalog, kullanıcı/rol, şikâyet ve audit aramaları.
## İş kuralları
Audit yalnız backend yazılır ve değiştirilemez; before/after PII minimize edilir; hassas admin okuma audit kararı açıktır. Manager kendi servis scope'u dışına çıkamaz.
## Backend işlemleri
Admin callable; role claims; katalog/şikâyet yönetimi; audit writer ortak. Audit yazımı kritik mutasyonla birlikte tasarlanır.
## Authentication ve Authorization
Custom claim + aktif admin; admin MFA önerilir; manager service scope; destek erişimi gerekçe ister.
## Validasyon
Action/resource enum; search limiti; audit snapshot boyutu ve PII allowlist.
## Hata yönetimi
Audit yazılamazsa kritik mutasyon commit edilmez veya güvenilir outbox'a alınır.
## Diğer modüllerle ilişkiler
Tüm modüller audit üretir; Auth, Catalog, Complaints.
## Test senaryoları
T-AUD-01 client audit write denied; 02 admin role update logged; 03 non-admin denied; 04 manager cross-service denied; 05 append-only.
## Kodlama standartları
Audit helper/action enum merkezi; secrets/mesaj gövdesi yok; admin listeleri sayfalı.
