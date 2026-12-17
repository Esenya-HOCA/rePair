# Prompt – Repair Requests and Images

`docs/modules/05-repair-requests-media.md` üzerinden talep sihirbazı ve resim yüklemeyi uygula. `createRepairRequest` ürün sahipliğini ve kategori tutarlılığını callable'da doğrulasın; yükleme path'i rastgele ve talebe bağlı olsun; MIME/boyut/adet sınırı hem istemci hem backend/rules tarafında denetlensin. Durum geçişlerini UI'dan doğrudan yazma. Orphan cleanup ve idempotency ekle. T-REQ-01..07, Storage cross-request negatif testleri.
