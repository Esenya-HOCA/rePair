# Prompt – Tracking, History, Warranty

`docs/modules/09-tracking-history-warranty.md` uyarınca state machine, timeline, servis geçmişi ve garanti ekranlarını uygula. `advanceRepairStage` mevcut durum sürümünü transaction içinde kontrol edip request projection ve append-only event'i birlikte yazar. Completion history projection tekrar çalışmaya dayanıklı olsun. T-TRACK-01..06; event alanlarının istemciden yazılamadığı Rules testleri.
