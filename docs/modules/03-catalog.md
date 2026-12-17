# Modül 03 – Ürün Kategorileri ve Markalar

## Modül amacı
Ürün/talep formlarında tutarlı kategori ve marka sözlüğü sağlamak.
## Fonksiyonel gereksinimler
FR-009, FR-010, FR-011.
## Kullanılacak veri modelleri
`ProductCategory(id,name,slug,parentId,isActive,sortOrder)`; `Brand(id,name,categoryIds,isActive)`.
## Koleksiyonlar
`product_categories`, `brands`, `audit_logs`.
## Ekranlar
SCR-07 ürün formu seçimleri, SCR-08 talep formu, SCR-20 katalog yönetimi.
## İş kuralları
Pasif kayıt yeni seçimde sunulmaz; mevcut geçmiş referansları korunur. Slug/normalize isim benzersizliği backend tarafından sağlanır; kullanılan kayıt fiziksel silinmez.
## Backend işlemleri
Admin callable CRUD/archival ve audit; public signed-in read; kategori/marka tutarlılık kontrolü.
## Authentication ve Authorization
Tümü aktif katalogu okuyabilir; PLATFORM_ADMIN yazabilir.
## Validasyon
İsim normalize; parent döngüsü yasak; categoryIds geçerli aktif kategori; sortOrder integer.
## Hata yönetimi
Eski kategori/marka referansı arşivliyse etiketi göster, yeni kayıt seçiminden çıkar; katalog yüklemede cache + retry.
## Diğer modüllerle ilişkiler
Products, Repair Requests, Technician Skills, Services.
## Test senaryoları
T-CAT-01 aktif katalog okuma; 02 admin create/update; 03 müşteri write reddi; 04 kullanılan kategori archive ve geçmiş görüntüsü; 05 yinelenen slug reddi.
## Kodlama standartları
Enum yerine sunucu katalog ID'si; repository'de cache; admin formunda soft delete ve onay.
