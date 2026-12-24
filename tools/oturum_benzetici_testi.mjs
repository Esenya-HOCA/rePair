import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';

const proje = 'demo-repair';
const kimlikAdresi = 'http://127.0.0.1:9099';
const veriAdresi = 'http://127.0.0.1:8080';
const kok = 'projects/' + proje + '/databases/(default)/documents';
const parola = 'EmulatorTest123!';
const istek = async (adres, govde, belirtec) => {
  const cevap = await fetch(adres, {
    method: govde ? 'POST' : 'GET',
    headers: {
      ...(govde ? {'Content-Type': 'application/json'} : {}),
      ...(belirtec ? {Authorization: 'Bearer ' + belirtec} : {}),
    },
    ...(govde ? {body: JSON.stringify(govde)} : {}),
  });
  const veri = await cevap.json();
  return {durum: cevap.status, veri};
};
function basarili(sonuc) {
  assert.ok(sonuc.durum >= 200 && sonuc.durum < 300, JSON.stringify(sonuc));
  return sonuc.veri;
}
function reddedildi(sonuc) {
  assert.equal(sonuc.durum, 403, JSON.stringify(sonuc));
}
const auth = (yol, veri) => istek(kimlikAdresi + '/identitytoolkit.googleapis.com/v1/accounts:' + yol + '?key=fake', veri);
async function kullaniciOlustur() {
  const email = 'test-' + randomUUID() + '@example.com';
  const yeni = basarili(await auth('signUp', {email, password: parola, returnSecureToken: true}));
  basarili(await auth('sendOobCode', {requestType: 'VERIFY_EMAIL', idToken: yeni.idToken}));
  const kodlar = basarili(await istek(kimlikAdresi + '/emulator/v1/projects/' + proje + '/oobCodes'));
  const kod = kodlar.oobCodes.find(k => k.email === email && k.requestType === 'VERIFY_EMAIL');
  assert.ok(kod, 'Doğrulama kodu bulunamadı');
  basarili(await auth('update', {oobCode: kod.oobCode}));
  const giris = basarili(await auth('signInWithPassword', {email, password: parola, returnSecureToken: true}));
  return {uid: giris.localId, email, token: giris.idToken};
}
function deger(x) {
  if (x === null) return {nullValue: null};
  if (typeof x === 'boolean') return {booleanValue: x};
  if (typeof x === 'string') return {stringValue: x};
  if (Array.isArray(x)) return {arrayValue: {values: x.map(deger)}};
  throw new Error('Desteklenmeyen değer');
}
function yaz(yol, alanlar, zamanlar = [], guncelleme = false) {
  const fields = Object.fromEntries(Object.entries(alanlar).map(([k,v]) => [k,deger(v)]));
  return {
    update: {name: kok + '/' + yol, fields},
    ...(guncelleme ? {updateMask: {fieldPaths: Object.keys(alanlar)}} : {}),
    ...(zamanlar.length ? {updateTransforms: zamanlar.map(fieldPath => ({fieldPath, setToServerValue: 'REQUEST_TIME'}))} : {}),
  };
}
const commit = (writes, token) => istek(veriAdresi + '/v1/' + kok + ':commit', {writes}, token);
const profil = u => yaz('users/' + u.uid, {
  uid: u.uid, email: u.email, displayName: 'Test Kullanıcı',
  role: 'CUSTOMER', accountStatus: 'ACTIVE', emailVerified: true,
}, ['createdAt', 'updatedAt']);

const musteri = await kullaniciOlustur();
const yonetici = await kullaniciOlustur();
basarili(await commit([profil(musteri)], musteri.token));
basarili(await commit([profil(yonetici)], yonetici.token));
// Yalnız yerel emülatörde ilk yönetici ve örnek servis hazırlanır.
const servis = 'test-' + randomUUID();
basarili(await commit([
  yaz('users/' + yonetici.uid, {role: 'PLATFORM_ADMIN'}, [], true),
  yaz('service_providers/' + servis, {name: 'Test Servis', isActive: true}),
], 'owner'));
reddedildi(await commit([yaz('users/' + musteri.uid, {role: 'PLATFORM_ADMIN'}, ['updatedAt'], true)], musteri.token));
const kategori = 'test-' + randomUUID();
const marka = 'test-' + randomUUID();
basarili(await commit([
  yaz('product_categories/' + kategori, {name: 'Telefon'}),
  yaz('brands/' + marka, {name: 'Marka', categoryIds: [kategori]}),
], 'owner'));
const urunId = 'test-' + randomUUID();
basarili(await commit([yaz('products/' + urunId, {
  ownerId: musteri.uid, categoryId: kategori, brandId: marka,
  model: 'Model', nickname: null, warrantyStatus: 'UNKNOWN',
}, ['createdAt', 'updatedAt'])], musteri.token));
reddedildi(await istek(veriAdresi + '/v1/' + kok + '/products/' + urunId, undefined, yonetici.token));
basarili(await commit([yaz('products/' + urunId, {model: 'Yeni model'}, ['updatedAt'], true)], musteri.token));
reddedildi(await commit([yaz('products/' + urunId, {ownerId: yonetici.uid}, ['updatedAt'], true)], musteri.token));
const talep = musteri.uid + '_TECHNICIAN';
basarili(await commit([yaz('role_requests/' + talep, {
  userId: musteri.uid, requestedRole: 'TECHNICIAN', serviceId: servis, status: 'PENDING',
}, ['createdAt', 'updatedAt'])], musteri.token));
const karar = yaz('role_requests/' + talep, {
  status: 'APPROVED', reviewedBy: yonetici.uid,
}, ['reviewedAt', 'updatedAt'], true);
const rol = yaz('users/' + musteri.uid, {
  role: 'TECHNICIAN', serviceId: servis, roleRequestId: talep,
}, ['updatedAt'], true);
reddedildi(await commit([karar, rol], musteri.token));
basarili(await commit([karar, rol], yonetici.token));
console.log('Oturum, profil, rol talebi, yetkisiz değişiklik ve yönetici onayı testleri geçti.');


