# Modül 01 – Kimlik Doğrulama ve Rol Yönetimi

## Modül amacı
Oturumu güvenli yönetmek ve doğrulanmış rol/kapsama göre deneyim sağlamak.

## Fonksiyonel gereksinimler
FR-001, FR-003, FR-004, FR-005, FR-008. E-posta kayıt/giriş/çıkış/şifre sıfırlama; rol talebi; bekleyen hesabı kısıtlama; yönetici onayı.

## Kullanılacak veri modelleri
`UserProfile(uid,email,displayName,role,accountStatus,emailVerified)`; `RoleRequest(userId,requestedRole,serviceId,status,reviewedBy,reviewedAt)`.

## Koleksiyonlar
`users`, `role_requests`, `audit_logs` (sözlük: [data-model](../data-model.md)).

## Ekranlar
SCR-01 Açılış, SCR-02 Giriş, SCR-03 Kayıt/rol talebi, SCR-04 Şifre sıfırlama; admin onayı SCR-20.

## İş kuralları
BR-009, BR-011. Kayıtta role alanı istemciden kabul edilmez; varsayılan CUSTOMER/PENDING kararı açık. PLATFORM_ADMIN yalnız özel admin akışıyla atanır. Askıya alınmış veya e-posta doğrulanmamış hesap hassas yazma yapamaz.

## Backend işlemleri
Firebase Auth; `requestRoleChange`, `approveRoleRequest`, `setUserRole` callable; custom claim güncelleme ve audit. Token yenilenmesi/claim cache durumu yönetilir.

## Authentication ve Authorization
Auth UID; Firestore profile rolü UI yönlendirmesi için, güvenilir claim/backend doğrulaması yetki için. MFA admin için önerilir. Kullanıcı kendi `role`, `accountStatus`, `serviceId` alanını değiştiremez.

## Validasyon
E-posta normalize; parola Auth politikasına uygun; ad uzunluğu/telefon formatı; rol isteği izinli enum; aynı anda tek bekleyen istek.

## Hata yönetimi
Yanlış parola ve bulunamayan hesap için gereksiz hesap keşfi yaratmayan mesaj; ağ/limit hatasında retry; expired token'da kontrollü yeniden giriş.

## Diğer modüllerle ilişkiler
Bütün modüller UserProfile ve claim'e dayanır; servis üyeliği 06; yönetim/audit 13.

## Test senaryoları
T-AUTH-01 kayıt/giriş; 02 parola sıfırlama; 03 self-role escalation reddi; 04 pending/suspended kısıt; 05 onay sonrası claim/token yenileme; 06 sign-out sonrası korumalı rota.

## Kodlama standartları
Auth SDK çağrısı repository'de; UI auth exception'larını domain hata tiplerine eşler. Router redirect saf ve test edilebilir. Token/parola loglanmaz; claim güncelleme callable dışına çıkmaz.
