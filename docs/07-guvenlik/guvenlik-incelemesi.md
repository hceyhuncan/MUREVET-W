Murevet · Güvenlik İncelemesi (kurallar, fonksiyonlar, istemci veri katmanı) · v0.1 · 2026-12-02 · A07 (R13 Uygulama Güvenliği) · İnceleyen: A05 (R09) teknik doğruluk, risk kabulü Can · Durum: İncelemede

> Kapsam: `firebase/firestore.rules`, `firebase/storage.rules`, `firebase/functions/src/{index,codes,validate}.ts`, `app/lib/data/services/*.dart`, ilgili UI bağlantıları. Satır numaraları 2026-12-02 çalışma kopyasına göredir.
> Yöntem: el ile kod okuması. **Çalıştırılmayan kontroller:** emülatör kural testleri (`npm run test:rules`), bağımlılık açık taraması (`npm audit`, `flutter pub outdated`), sır taraması (gitleaks vb.), gerçek cihazda EXIF kontrolü, Firebase Console ayarları (App Check, Auth sağlayıcıları, bütçe uyarısı, veri konumu). Bu bulgular yeniden üretilerek doğrulanmadı; her biri kod kanıtına dayanır.
> Düzeltme bu belgede yapılmadı. Düzeltmeyi A06 (R11) yapar, kapatma doğrulamasını R13 yapar.
> Güven düzeyi: Orta (kod okuması tam, çalışma zamanı doğrulaması yok).

## Özet

| Kimlik | Önem | Başlık | Durum |
|---|---|---|---|
| G-01 | **Yüksek** | Kod deneme sınırı anonim hesap yenilenerek aşılabiliyor; App Check yok | Açık |
| G-02 | **Yüksek** | Yasal metin bağlantıları uygulamada çalışmıyor; içerik kuralları kabul adımı yok (Play UGC ve gizlilik politikası şartı) | Düzeltildi (2026-12-02, A01): bağlantılar url_launcher ile `/yasal/*.html` açıyor; paylaşım penceresinde içerik kuralları bildirimi ve koşullar bağlantısı var. Sayfaların Hosting'e yüklenmesi Can'ın adımı. |
| G-03 | Orta | Çıkarılan davetli yeni anonim kimlikle aynı kodla geri girebiliyor | Açık |
| G-04 | Orta | Medya indirme URL'leri (token) güvenlik kurallarını atlar; çıkarma/gizleme erişimi kesmez | Açık |
| G-05 | Orta | Storage yüklemeleri gönderiye bağlı değil ve kotasız (maliyet saldırısı, yetim dosya) | Açık |
| G-06 | Orta | Gönderi/yorumda yazar adı serbestçe yazılabiliyor (kimliğe bürünme) | Açık |
| G-07 | Orta | Hesap silme eksik: şikayetler, yetim dosyalar; atomik değil; test yok | Açık |
| G-08 | Orta | Medya meta verisi (EXIF/GPS, video konumu) temizlenmiyor | Açık |
| G-09 | Orta | Çift kodu yenilenemiyor/iptal edilemiyor, sahip çıkarılamıyor | Açık |
| G-10 | Orta | Yönetici yetkisi: geri alma yok, iz kaydı yok, ikinci faktör zorunluluğu yok | Açık |
| G-11 | Düşük | Yorum/beğeni kurallarında üst gönderi kontrolü ve tutarlılık eksikleri | Açık |
| G-12 | Düşük | Gönderi, yorum ve şikayet oluşturmada hız sınırı yok | Açık |
| G-13 | Düşük | `users/{uid}` belgesine istemci e-posta yazabiliyor (veri minimizasyonu) | Açık |
| G-14 | Düşük | Davetli kodu ve görüntüleme süresiz | Açık |

Kritik bulgu yok. Not: Kurallar ve fonksiyonlar genel olarak iyi kurgulanmış (alan beyaz listesi, `request.time` ile pencere, sayaçların sunucuda tutulması, kodların istemciye kapalı olması, kriptografik `randomInt`).

---

## G-01 · Yüksek · Kod deneme sınırı aşılabiliyor, App Check yok
- **Bileşen:** `firebase/functions/src/index.ts:17-18, 59, 71-74`; `app/lib/data/services/firebase_auth_repository.dart:23-25`; `app/pubspec.yaml` (App Check paketi yok); `codes.ts:5`.
- **Açıklama:** Hatalı deneme sayacı `joinAttempts/{uid}` ile **uid başına** tutuluyor. Uid anonim oturumdan geliyor ve istemci sınırsız sayıda yeni anonim hesap açabilir; her yeni hesap 10 yeni deneme hakkı alır. Callable fonksiyonlarda `enforceAppCheck` yok, uygulamada App Check yok; bu yüzden istekler uygulama dışından da yapılabilir. Ayrıca sayaç okuması (71-74) işlem dışında, eşzamanlı isteklerle sınır aşılabilir. Davetli kodu 7 karakter / 31 harfli alfabe (≈2,75×10^10 olasılık); düğün sayısı arttıkça rastgele denemeyle **herhangi bir** düğüne girme olasılığı artar. Girilen düğünde tüm fotoğraflar ve davetli adları görülür. Yan etki: anonim hesap ve fonksiyon çağrısı maliyeti (maliyet saldırısı).
- **Yeniden üretme (güvenli düzey):** Emülatörde iki ayrı anonim oturumla ardışık 10'ar hatalı `joinWithCode` çağrısı; ikinci oturumun engellenmediği görülür. Üretimde denenmez.
- **Öneri:** (1) Firebase App Check (Play Integrity) + tüm callable'larda `enforceAppCheck: true`, Firestore/Storage için App Check zorlaması. (2) Sayaç uid'ye ek olarak App Check token / cihaz düzeyinde ve **global** (ör. dakikalık toplam hatalı deneme alarmı) tutulsun. (3) Sayaç okuma-yazma tek işlemde. (4) Anonim hesap oluşturma için Identity Platform kota/engelleme ayarı (DOĞRULA). (5) Bütçe uyarısı.
- **Sahip:** A06 (R11) · **Durum:** Açık

## G-02 · Yüksek · Yasal bağlantılar çalışmıyor, içerik kuralları kabulü yok (uyum)
- **Bileşen:** `app/lib/ui/features/gate/gate_view.dart:42` ve `app/lib/ui/features/settings/settings_view.dart:51` (`const LegalLinks()` `onOpen` olmadan; `legal_links.dart:17-19` `onOpen?.call` boşa düşer). `app/lib/l10n/app_tr.arb` içinde içerik kuralları/kabul metni yok.
- **Açıklama:** Gizlilik politikası, koşullar ve KVKK bağlantılarına dokunulduğunda hiçbir şey olmuyor. Play gizlilik politikasının uygulama içinden erişilebilir olmasını ve UGC uygulamalarında kullanıcıların içerik kurallarını kabul etmesini bekler (DOĞRULA: Play "User Generated Content" ve "User Data" politikaları, bu oturumda birincil kaynaktan açılmadı). Ürün tanımı M11 de "paylaşmadan önce içerik kurallarını kabul" diyor. Bu bir yayın engelidir (mağaza reddi riski), güvenlik açığı değildir.
- **Öneri:** `firebase/yasal/*.html` sayfaları herkese açık bir Hosting hedefinde yayınlanınca (mevcut `hosting:admin` hedefi `noindex` ve SPA yönlendirmesi içerir, ayrı hedef önerilir) `LegalLinks` URL'leri açsın; kod girişinde "Kullanım Koşulları ve içerik kurallarını kabul ediyorum" adımı; kabul zamanı/sürümü üye belgesinde tutulsun.
- **Sahip:** A04/A06 · **Durum:** Açık

## G-03 · Orta · Çıkarılan davetli geri girebiliyor
- **Bileşen:** `index.ts:99-101` (engel yalnızca aynı uid için), `index.ts:249` (hesap silme `removed` kaydını da siler).
- **Açıklama:** Sahip bir davetliyi `removed` yapınca engel yalnızca o anonim uid'ye bağlıdır. Kişi uygulama verisini silip veya "Hesabımı sil" deyip yeni anonim oturumla aynı davetli koduyla yeniden girer. Karar 004'deki önlem (kodu yenilemek) tüm davetlilere yeni kod dağıtmayı gerektirir.
- **Öneri:** Ürün kararı (A01): kabul edilen risk olarak kayda geçirilsin **veya** App Check cihaz sinyali / düğün başına "çıkarılanlar" listesi ile ek engel. Sahibe "çıkardığınız kişi yeni kimlikle dönebilir, gerekirse kodu yenileyin" uyarısı.
- **Sahip:** A01 karar, A06 · **Durum:** Açık

## G-04 · Orta · İndirme URL'leri kuralları atlar
- **Bileşen:** `app/lib/data/services/firestore_memories_repository.dart:48-54` (`getDownloadURL`); `firebase/storage.rules:29` (okuma yalnızca `isMember`, gizli gönderi ve modül kontrolü yok).
- **Açıklama:** `getDownloadURL` belirteçli, kalıcı bir URL üretir; URL'yi bilen herkes (üye olmasa da) dosyayı indirir ve Storage kuralları uygulanmaz. Üye çıkarıldığında veya gönderi gizlendiğinde daha önce alınmış URL çalışmaya devam eder. Ayrıca Storage okuma kuralı gönderinin `hidden` durumunu ve `paylasim.enabled`'ı kontrol etmez. "Kapalı alan" vaadi bir üyenin bağlantıyı paylaşmasıyla delinir.
- **Öneri:** İstemci `getData()`/SDK üzerinden kurallı indirme veya kısa ömürlü imzalı URL üreten bir fonksiyon; gizleme/çıkarma sonrası belirteç iptali (dosya meta verisinden token yenileme). Storage okumada gönderi durumu kontrolü (Firestore `get` ile).
- **Sahip:** A06 · **Durum:** Açık

## G-05 · Orta · Kotasız, gönderiye bağlı olmayan yükleme
- **Bileşen:** `firebase/storage.rules:23-26, 31-32`.
- **Açıklama:** Aktif bir üye, yükleme penceresinde herhangi bir `posts/{p}` yoluna (Firestore belgesi olmadan) 150 MB'a kadar sınırsız sayıda dosya yükleyebilir. `contentType` istemci beyanıdır, içerik doğrulanmaz. Belgesiz dosyalar hiçbir akışta görünmez, `onPostDelete` ve `deleteAccount` tarafından da silinmez. Davetli kodu geniş paylaşıldığı için (Karar 004) her kod sahibi bunu yapabilir. Sonuç: depolama/çıkış maliyeti ve yetim kişisel veri.
- **Öneri:** Kullanıcı/düğün başına yükleme kotası (sayaç belgesi + kural), yetim dosyaları silen zamanlanmış fonksiyon (ör. 24 saat belgesiz dosyalar), yükleme sonrası sunucuda MIME/sihirli bayt kontrolü, bütçe uyarısı.
- **Sahip:** A06 · **Durum:** Açık

## G-06 · Orta · Yazar adı sahteciliği
- **Bileşen:** `firebase/firestore.rules:165` (posts `authorName`), `:191` (comments `authorName`), `:111-112` (üye kendi `displayName`'ini serbestçe değiştirir).
- **Açıklama:** Kural yalnızca uzunluğu kontrol eder; `authorName` üye belgesindeki adla eşleştirilmez. İstemci uygulaması doğru adı yazsa da (`_myName`) doğrudan API çağrısıyla başka bir davetlinin veya gelin/damadın adıyla içerik paylaşılabilir. Taciz ve kimliğe bürünme UGC riskidir.
- **Öneri:** Kuralda `data().authorName == memberDoc(w).data.displayName`, ya da ad alanını sunucu tetikleyicisinde doldurmak. Sahip adlarının yanında "Çift" rozeti (UI).
- **Sahip:** A06 · **Durum:** Açık

## G-07 · Orta · Hesap silme eksik
- **Bileşen:** `firebase/functions/src/index.ts:235-260`; `firebase/functions/test/functions/` içinde `deleteAccount` testi yok.
- **Açıklama:** (a) Kullanıcının oluşturduğu `reports` belgeleri (`reporterUid`) ve kendisi hakkındaki `member` türü şikayetler silinmiyor/anonimleşmiyor. (b) Firestore belgesi olmayan Storage dosyaları (G-05) silinmiyor. (c) Adımlar sırayla ve işlemsiz; ortada hata olursa kısmi silme kalır (yeniden çağrı büyük ölçüde idempotent ama garanti edilmedi). (d) Tek sahibin silinmesi düğünü sahipsiz bırakır. (e) `users/{uid}/memberships` listesinde olmayan bir düğündeki gönderiler silinmez. Hesap silme sayfasında ve KVKK metninde "silinir" denen her öğe bu davranışla eşleşmelidir.
- **Öneri:** Şikayetlerde `reporterUid` alanını silme/anonimleştirme; `weddings/*/posts` için `collectionGroup('posts').where('authorUid','==',uid)` ile tarama; Storage'da `uploaderUid` meta verisine göre temizlik; hata durumunda yeniden deneme kuyruğu; emülatör testi; sahip silinince Lotus'a bildirim.
- **Sahip:** A06 · **Durum:** Açık

## G-08 · Orta · Meta veri temizlenmiyor
- **Bileşen:** `app/lib/data/services/media_picker.dart:31`, `firestore_memories_repository.dart:85-88`.
- **Açıklama:** Dosya seçildiği gibi yükleniyor; kodda EXIF/GPS veya video konum meta verisini kaldıran adım yok. `image_picker` yeniden boyutlandırırken EXIF etiketlerini kopyalayabilir; Android Fotoğraf Seçici'nin konumu kaldırıp kaldırmadığı doğrulanmadı (DOĞRULA, gerçek cihazda). Video dosyaları için temizleme hiç yok. Diğer üyeler dosyayı indirip çekim yerini (ör. ev adresi) görebilir.
- **Öneri:** Yükleme öncesi istemcide veya yükleme sonrası sunucuda (Storage tetikleyicisi) görsellerden EXIF/GPS, videolardan konum atomlarını kaldırma; gerçek cihazda test (A08).
- **Sahip:** A06, test A08 · **Durum:** Açık

## G-09 · Orta · Çift kodu yönetimi
- **Bileşen:** `index.ts:96-115` (en fazla 2 sahip), `:139` (çift kodu bir kez üretilir), `:175-193` (yalnız davetli kodu yenilenir); `firestore.rules:114-116` (sahip yalnız `guest` rolünü değiştirebilir).
- **Açıklama:** Çift kodu süresiz geçerli ve yenilenemiyor. Çiftten biri henüz katılmadıysa ve kod sızarsa, kodu bilen kişi sahip olur: tüm LCV'leri, davet kodlarını, şikayetleri görür, içerik gizler/siler, davetli çıkarır. Bir sahibi düğünden çıkarmanın da yolu yok.
- **Öneri:** Yönetici için `adminRotateOwnerCode` ve `adminRemoveOwner`; iki sahip katıldıktan sonra çift kodunu otomatik pasifleştirme.
- **Sahip:** A06 · **Durum:** Açık

## G-10 · Orta · Yönetici yetkisi yönetimi
- **Bileşen:** `index.ts:196-202` (`adminGrant`); `firestore.rules:97, 102, 144, 201` (yönetici tüm düğünleri, kodları, LCV'leri, şikayetleri okur).
- **Açıklama:** Her yönetici e-postayla başka yönetici atayabilir; yetki geri alma fonksiyonu ve işlem iz kaydı yok; panel Google girişinde ikinci faktör zorunlu tutulmuyor (Workspace politikasına bağlı, bilinmiyor). Bir yönetici hesabının ele geçirilmesi tüm düğünlerin verisine erişim demektir.
- **Öneri:** `adminRevoke`, `adminAudit` koleksiyonuna her yönetici işleminin kaydı, yönetici atamayı yalnızca Can'a (süper yönetici) sınırlama, Google hesaplarında 2 adımlı doğrulama zorunluluğu, yöneticilerin `hd` (şirket alan adı) kontrolü.
- **Sahip:** A06, karar Can · **Durum:** Açık

## G-11 · Düşük · Yorum/beğeni kural tutarlılığı
- **Bileşen:** `firestore.rules:180-181` (beğeni üst gönderinin varlığını kontrol etmez), `:186-187` (gizlenmiş gönderinin yorumları, gönderi kimliğini bilen üyeye okunur), `:188-193` (gizli/silinmiş gönderiye yorum yazılabilir), `:194` (yorum gizleme `weddingOpen` istemez, gönderi gizleme `:173` ister).
- **Öneri:** Üst gönderi `exists` ve `status == 'visible'` kontrolü; tutarlı `weddingOpen` kullanımı.

## G-12 · Düşük · Hız sınırı yok
- **Bileşen:** `firestore.rules:159, 188, 202`.
- **Açıklama:** Gönderi, yorum ve şikayet oluşturmada sayı sınırı yok; şikayette hedefin varlığı doğrulanmıyor. Spam ve sahte şikayet seli mümkün.
- **Öneri:** Kullanıcı başına sayaç veya fonksiyon üzerinden oluşturma; App Check (G-01).

## G-13 · Düşük · İstemci e-posta yazabiliyor
- **Bileşen:** `firestore.rules:78-82`.
- **Açıklama:** Karar 003 ile uygulama e-posta toplamıyor, ama kural anonim kullanıcının kendi belgesine `email` yazmasına izin veriyor. Veri envanteriyle çelişen veri birikebilir.
- **Öneri:** `email` alanını kuraldan çıkarmak (panel için gerekiyorsa yalnız yöneticiye).

## G-14 · Düşük · Süresiz kod ve görüntüleme
- **Bileşen:** `index.ts:94` (yalnız `status` kontrolü), veri modeli "Görüntüleme süresizdir".
- **Açıklama:** Düğün yönetici kapatmadıkça davetli kodu sonsuza dek yeni katılım sağlar; içerik süresiz saklanır. Saklama sınırlaması ilkesi açısından risk.
- **Öneri:** Katılım için son tarih (ör. yükleme penceresi + 30 gün), arşiv süresi sonunda otomatik kapanış.

---

## Tehdit modeli özeti (STRIDE, kısa)

| Varlık | Tehdit | Olasılık | Etki | Önlem | Durum |
|---|---|---|---|---|---|
| Düğün fotoğrafları | Yetkisiz erişim (kod tahmini G-01, URL sızması G-04) | Orta | Yüksek | App Check, global sınır, kurallı indirme | Açık |
| Davetli kodu | Geniş paylaşım, sızma | Yüksek (tasarım gereği) | Orta | Kod yenileme, çıkarma | Kabul edilen tasarım (Karar 004), G-03 |
| Çift kodu | Sızma → sahip yetkisi | Düşük | Yüksek | G-09 | Açık |
| Yönetici hesabı | Hesap ele geçirme | Düşük | Kritik | 2FA, iz kaydı, geri alma (G-10) | Açık |
| Bulut maliyeti | Yükleme/çağrı seli | Orta | Orta | Kota, App Check, bütçe uyarısı (G-05) | Açık |
| Kullanıcı kimliği | Ad sahteciliği | Orta | Orta | G-06 | Açık |
| Silme hakkı | Eksik silme | Yüksek (kesin eksik) | Orta (KVKK/Play) | G-07 | Açık |

## Yayın öncesi güvenlik özeti (şu anki hâl)
- Açık Yüksek: G-01, G-02. Yayın öncesi kapatılmalı veya Can tarafından yazılı risk kabulüne alınmalı.
- Doğrulanan düzeltme: yok (henüz düzeltme gelmedi).
- Sır taraması yapılmadı; `scripts/ilk-yonetici.mjs` anahtar dosyası kullanmıyor [Doğrulandı].
- Sonraki adım: A06 düzeltme PR'ları → R13 emülatör testleriyle doğrulama → A08'e güvenlik test senaryoları (G-01, G-04, G-05, G-06, G-07).
