// Yalnız yerel demo emülatörü içindir.
const proje = 'demo-repair';
const adres = 'http://127.0.0.1:8080/v1/projects/' + proje + '/databases/(default)/documents';
const kok = 'projects/' + proje + '/databases/(default)/documents';
async function istek(yol, govde) {
  const cevap = await fetch(adres + yol, {
    method: govde ? 'POST' : 'GET',
    headers: {Authorization: 'Bearer owner', 'Content-Type': 'application/json'},
    ...(govde ? {body: JSON.stringify(govde)} : {}),
  });
  const veri = await cevap.json();
  if (!cevap.ok) throw new Error(JSON.stringify(veri));
  return veri;
}
const metin = stringValue => ({stringValue});
const mantik = booleanValue => ({booleanValue});
const liste = values => ({arrayValue: {values: values.map(metin)}});
const yeni = (yol, fields) => ({
  update: {name: kok + '/' + yol, fields},
  currentDocument: {exists: false},
  updateTransforms: ['createdAt','updatedAt'].map(fieldPath => ({fieldPath, setToServerValue: 'REQUEST_TIME'})),
});
async function yoksaEkle(yol, alanlar) {
  const cevap = await fetch(adres + '/' + yol, {headers: {Authorization: 'Bearer owner'}});
  if (cevap.status === 404) await istek(':commit', {writes: [yeni(yol, alanlar)]});
  else if (!cevap.ok) throw new Error('Belge okunamadı: ' + yol);
}
await yoksaEkle('product_categories/demo-telefon', {
  name: metin('Telefon'), slug: metin('telefon'), iconKey: metin('phone'),
  isActive: mantik(true), sortOrder: {integerValue: '1'},
});
await yoksaEkle('brands/demo-marka', {
  name: metin('Örnek Marka'), normalizedName: metin('ornek marka'),
  categoryIds: liste(['demo-telefon']), isActive: mantik(true),
});
await yoksaEkle('service_providers/demo-servis', {
  name: metin('Örnek Servis'), description: metin('Yerel test servisi'),
  categoryIds: liste(['demo-telefon']), brandIds: liste(['demo-marka']),
  isActive: mantik(true), isVerified: mantik(false),
});
const arg = process.argv.slice(2);
if (arg.length) {
  if (arg.length !== 2 || arg[0] !== '--admin' || !/^[a-zA-Z0-9_-]{1,128}$/.test(arg[1])) {
    throw new Error('Kullanım: node tools/benzetici_hazirla.mjs [--admin UID]');
  }
  const uid = arg[1];
  const profil = await istek('/users/' + uid);
  if (profil.fields.accountStatus?.stringValue !== 'ACTIVE') throw new Error('Profil etkin değil.');
  await istek(':commit', {writes: [{
    update: {name: kok + '/users/' + uid, fields: {role: metin('PLATFORM_ADMIN')}},
    updateMask: {fieldPaths: ['role']},
    currentDocument: {exists: true},
    updateTransforms: [{fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'}],
  }]});
  console.log('Yerel yönetici atandı:', uid);
} else {
  const sonuc = await istek('/users?pageSize=100');
  for (const belge of sonuc.documents ?? []) {
    console.log(belge.name.split('/').pop(), belge.fields?.email?.stringValue, belge.fields?.role?.stringValue);
  }
  console.log('Örnek kategori, marka ve servis hazır. Yönetici atamak için --admin UID kullanın.');
}

