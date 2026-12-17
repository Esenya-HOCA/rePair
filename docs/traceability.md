# Gereksinim – Modül – Ekran – Koleksiyon – Test İzlenebilirliği

| Gereksinim | Modül | Ekran | Firestore koleksiyonu | Test kimlikleri |
|---|---|---|---|---|
| FR-001..005 | 01 Auth/Roles | SCR-01..04, SCR-20 | users, role_requests, audit_logs | T-AUTH-01..06 |
| FR-006..008 | 02 User Management / 13 Audit | SCR-05, SCR-18..20 | users, role_requests, audit_logs | T-USER-01..05, T-AUD-02..04 |
| FR-009..011 | 03 Catalog | SCR-07, SCR-08, SCR-20 | product_categories, brands | T-CAT-01..05 |
| FR-012..015 | 04 Products | SCR-05..08 | products, warranties | T-PROD-01..05 |
| FR-016..020 | 05 Requests/Media | SCR-08..10, SCR-13 | repair_requests, repair_images, repair_events | T-REQ-01..07, T-RULE-01..03 |
| FR-021..024 | 06 Services/Technicians | SCR-10, SCR-18..20 | service_providers, technicians, technician_skills, role_requests | T-SVC-01..05 |
| FR-025..028 | 07 Offers | SCR-09, SCR-11 | repair_offers, repair_requests, audit_logs, notification_outbox | T-OFF-01..06 |
| FR-029..031 | 08 Appointments | SCR-09, SCR-12, SCR-19 | appointments, appointment_slots, repair_events | T-APT-01..05 |
| FR-032..035 | 09 Tracking/History/Warranty | SCR-09, SCR-13, SCR-15 | repair_events, service_history, warranties | T-TRACK-01..06 |
| FR-036..037 | 10 Messaging | SCR-09, SCR-14 | messages, notifications | T-MSG-01..05 |
| FR-038..040 | 11 Reviews/Complaints | SCR-09, SCR-13, SCR-16, SCR-20 | reviews, complaints, repair_requests | T-REV-01..05 |
| FR-041..042 | 12 Notifications | SCR-17, tüm ana sayfalar | notifications, notification_outbox | T-NOTIF-01..05 |
| FR-043..044 | 13 Audit/Admin | SCR-20 | audit_logs, users, complaints, brands, product_categories | T-AUD-01..05 |
| NFR-001 | Tümü | Tümü | Tüm koleksiyonlar | T-RULE-01..10 |
| NFR-002 | 05,07,08,09,11,12,13 | SCR-08,09,12,13,16,17,20 | requests, offers, slots, events, reviews, outbox, audit | T-NFR-01..03 |
| NFR-003..004 | Tüm UI modülleri | SCR-01..20 | — | T-NFR-04..06 |
| NFR-005..008 | Tüm data modülleri | Liste/form ekranları | Tüm sorgulanan koleksiyonlar | T-NFR-07..10 |
| NFR-009..012 | Cross-cutting/Auth | Tümü | users, audit_logs ve tümü | T-NFR-11..14 |
| BR-001..002 | 04 Products, 05 Requests | SCR-06..09 | products, repair_requests | T-BR-01..02 |
| BR-003..005 | 06 Services, 07 Offers | SCR-09..11 | technicians, skills, offers, requests | T-BR-03..05 |
| BR-006 | 08 Appointments | SCR-12 | appointments, appointment_slots | T-BR-06 |
| BR-007 | 09 Tracking | SCR-13 | repair_events, repair_requests | T-BR-07 |
| BR-008 | 11 Reviews | SCR-16 | reviews, repair_requests | T-BR-08 |
| BR-009 | 01 Auth/Roles | SCR-02..04, SCR-20 | users, role_requests | T-BR-09 |
| BR-010 | 06 Services | SCR-19 | service_providers, technicians | T-BR-10 |
| BR-011..012 | Tüm backend modülleri | Tümü | Tüm koleksiyonlar | T-BR-11..12 |

## Cross-cutting test kataloğu

- **T-RULE-01..10:** anonim ret; kendi/başka kullanıcı scope'u; role escalation; manager tenant izolasyonu; immutable alanlar; status tampering; request/offer relation; message participant; Storage path/limit; audit write denial.
- **T-NFR-01..03:** transaction yarış/idempotency; backend otoritesi; retry ve hata sınıflaması.
- **T-NFR-04..06:** dar/geniş ekran, text scale, TalkBack/kontrast.
- **T-NFR-07..10:** limit/cursor, UTC/timezone, upload sınırı, ağ hatası/PII logging.
- **T-NFR-11..14:** katman bağımlılığı, claim refresh, disabled account, emulator konfigürasyonu.
- **T-BR-01..12:** her BR için başarı ve kenar/negatif durum; teklif kabulü ve slot için eşzamanlı yarış.

Her gereksinim en az bir modül, ekran/koleksiyon veya cross-cutting test kaydına bağlanmıştır. Uygulama sırasında test kimlikleri test dosyası adlarına veya test açıklamalarına taşınmalıdır.
