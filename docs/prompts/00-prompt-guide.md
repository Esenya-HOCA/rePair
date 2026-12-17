# RePair Modül Prompt'ları

Her prompt ayrı bir geliştirme oturumunda kullanılmak üzere tasarlanmıştır. Önce `docs/README.md`, `docs/data-model.md` ve ilgili modül dokümanını verin. Günlük 10 günlük planın dışına çıkan kapsamı eklemeyin. Kod üretimi başlamadan açık ürün kararlarını belirtin. Prompt'lar kodlama talimatıdır; bugünkü analiz teslimatının kod yazma izni olduğu anlamına gelmez.

## Ortak kalite kapısı
- Flutter/Dart, Riverpod, GoRouter ve Firebase mimarisine uy.
- Presentation → application → domain → data sınırlarını koru; widget içinde Firebase çağrısı yapma.
- Her yazma için yetki, alan allowlist'i ve server-side doğrulama tasarla.
- Kritik çoklu kayıt değişimini callable transaction ile yap; idempotency ve hata tiplerini tanımla.
- Loading/Error/Empty/Success, responsive, erişilebilir ekran durumlarını tamamla.
- İlgili T-* senaryolarını birim/widget/emulator testlerine bağla; test eklemeden işi tamamlandı sayma.
- Secret, token, mesaj gövdesi ve gereksiz PII loglama.
- PDD ile çelişki görürsen sessizce karar verme; varsayımı ve etkiyi raporla.
