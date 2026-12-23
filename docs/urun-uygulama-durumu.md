# Ürün modülü uygulama durumu

Ürünlerim ekranı products koleksiyonunu kullanır. Kayıt ekleme sırasında kategori,
marka, model ve isteğe bağlı ürün adı alınır. Marka seçenekleri seçilen kategoriye
göre süzülür. Model 1–100, ürün adı en çok 60 karakterdir.

Liste mevcut oturumun kullanıcı kimliğine göre sorgulanır. Ürün ayrıntısında
model ve ürün adı gösterilir. Düzenleme model ve ürün adıyla sınırlıdır. Silme
eylemi archivedAt alanını doldurarak arşivleme yapar. Arşivli ürünler listede
gösterilmez. Liste en çok 100 belge getirir.

Kategori ve marka seçenekleri product_categories ve brands koleksiyonlarından
okunur. Oturum yoksa ürün ekranı açıklama gösterir. Oturum açma akışı ve gerçek
Firestore erişimi bu değişiklik kapsamında doğrulanmamıştır. Backend
yetkilendirmesi tamamlanmış kabul edilmez.

## Doğrulama bekleyen senaryolar

- Ürün oluşturma, listeleme, düzenleme ve arşivleme.
- Kategori değişince marka seçiminin sıfırlanması.
- Boş katalog, bağlantı hatası ve yeniden açılışta ürünlerin yüklenmesi.
