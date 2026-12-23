# Bulut taslakları

İşlem taslakları ekranı 15 bölüm için Firestore üzerinde taslak oluşturma,
listeleme, düzenleme ve silme işlemlerini kullanır.

## Veri yapısı

Yol users/{uid}/workspace_drafts/{draftId} biçimindedir. sectionId bölümün
sabit kimliğidir. values form alanı adlarını metin değerleriyle eşler.
createdAt ve updatedAt sunucu zaman damgalarıdır. Liste bölüm başına en çok
100 kayıt getirir. Arama getirilen kayıtlar üzerinde yapılır.

Bu kayıtlar ürün, onarım talebi veya teklif koleksiyonlarına dönüşmez.
İş akışlarının gerçek kayıtları ayrıca uygulanmalıdır. Form sınırları istemci
üzerinde kontrol edilir. Oturum bulunmadığında taslak merkezi açılmaz.
Firestore erişiminin gerçek ortamda doğrulanması beklemektedir.

## Kabul senaryoları

- Oturum açıkken taslak oluşturulur ve listede görünür.
- Uygulama yeniden açıldığında kayıt tekrar yüklenir.
- Düzenleme ve onaylı silme sonucu listede görünür.
- Bağlantı veya erişim hatasında kullanıcıya hata gösterilir.
