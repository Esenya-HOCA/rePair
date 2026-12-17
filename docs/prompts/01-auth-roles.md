# Prompt – Authentication ve Roles

RePair `docs/modules/01-auth-roles.md` ve PDD'ye göre Auth/Role modülünü uygula. E-posta/şifre akışları, profil oluşturma, role request, güvenli GoRouter redirect ve pending/suspended davranışlarını oluştur. Self-role escalation'ı Firestore Rules ve backend'de kapat; privileged claims yalnız admin callable üzerinden yönetilsin. Riverpod provider/repository katmanlarını ayır, Auth hatalarını kullanıcı dostu domain hatalarına dönüştür. Emulator tests: T-AUTH-01..06 ve rules pozitif/negatif rol matrisi. Önce etkilenecek dosyaları ve varsayımları özetle.
