# Modül 12 – Bildirimler

## Modül amacı
Kritik iş olaylarını doğru kullanıcıya uygulama içi ve seçili push kanalında ulaştırmak.
## Fonksiyonel gereksinimler
FR-041–FR-042.
## Kullanılacak veri modelleri
`Notification`, `NotificationOutbox`, FCM token metadata.
## Koleksiyonlar
`notifications`, `notification_outbox`, `users`, ilgili iş koleksiyonları.
## Ekranlar
SCR-17 merkez; her ana ekranda unread badge.
## İş kuralları
Recipient backend tarafından olaydan çıkarılır; payload'da hassas veri yok; yalnız recipient okundu yazar; trigger idempotent.
## Backend işlemleri
Event trigger outbox üretir; worker retry/backoff ve FCM; token cleanup; in-app notification.
## Authentication ve Authorization
Kullanıcı yalnız kendi notification okur/okundu yazar; create ve outbox backend-only.
## Validasyon
Tip allowlist; payload uzunluğu; deep link erişim kontrolünden sonra açılır.
## Hata yönetimi
Push başarısızlığı in-app kaydı etkilemez; outbox retry ve terminal FAILED gözlemlenir.
## Diğer modüllerle ilişkiler
Offers, Appointments, Tracking, Messages, Complaints, Auth.
## Test senaryoları
T-NOTIF-01 doğru recipient; 02 duplicate event idempotent; 03 cross-user read denied; 04 push retry; 05 unauthorized deep link denied.
## Kodlama standartları
Bildirim domain event'ten; UI payload'a bağlı değil; FCM token korunur.
