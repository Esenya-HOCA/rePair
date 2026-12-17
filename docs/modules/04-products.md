# Modül 04 – Müşteri Ürünleri

## Modül amacı
Müşterinin sahip olduğu cihaz envanterini ve garanti özetini tutmak.
## Fonksiyonel gereksinimler
FR-012–FR-015.
## Kullanılacak veri modelleri
`Product(id,ownerId,categoryId,brandId,model,serialNumber,nickname,purchaseDate,warrantyEnd,warrantyStatus,archivedAt)`.
## Koleksiyonlar
`products`, `brands`, `product_categories`, `warranties`.
## Ekranlar
SCR-05 ana sayfa, SCR-06 liste/detay, SCR-07 ekle/düzenle, SCR-08 seçim.
## İş kuralları
BR-001/002. Talep ilişkili ürün başka kullanıcıya aktarılamaz; aktif talepteki ürünün kategori/markası değiştirilemez; arşivleme talep geçmişini silmez.
## Backend işlemleri
CRUD Rules allowlist veya callable; ürün sahipliği talep yaratmada transaction/backend doğrulanır.
## Authentication ve Authorization
Yalnız `ownerId == uid`; ilgili iş taraflarına sınırlı read, ancak düzenleme hakkı vermez.
## Validasyon
Model zorunlu; alan boyutları sınırlandırılmış; satın alma tarihi gelecekte olamaz; garanti tarihi satın almadan önce olamaz.
## Hata yönetimi
Çevrimdışı kaydetme iddiası yok; yarışta güncel sürümü yükle; arşivli ürün listede varsayılan gizli.
## Diğer modüllerle ilişkiler
Catalog, Requests/Media, Warranty, History.
## Test senaryoları
T-PROD-01 owner CRUD; 02 cross-user read/write reddi; 03 talep bağlı ürün kritik değişim reddi; 04 tarih validasyonu; 05 arşivli ürün yeni talepte reddi.
## Kodlama standartları
Form state Riverpod; seri numarası telemetry/log dışında; repository pagination kullanır.
