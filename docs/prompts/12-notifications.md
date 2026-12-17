# Prompt – Notifications

`docs/modules/12-notifications.md` temelinde in-app notification listesi, okundu durumu ve backend outbox/FCM işleyişini uygula. Recipient event'ten backend'de türet; outbox dedupe key ve retry/backoff kur; push hatası ana iş transaction'ını bozmasın. Deep link hedefinde yeniden authorization kontrol et. T-NOTIF-01..05.
