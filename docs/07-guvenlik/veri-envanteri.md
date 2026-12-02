Murevet · Veri Envanteri · v0.1 · 2026-12-02 · A07 (R14 Gizlilik ve Uyum) · İnceleyen: A01 (R01), A06 (R11), A09 (R16) · Durum: İncelemede

> TASLAK. Hukuki görüş değildir. Hukuki dayanak ve saklama süresi sütunları **öneridir**; yayından önce KVKK uzmanı/avukat incelemesi gerekir.
> Kaynak: repo çalışma kopyası `/home/user/murevet-w` (2026-12-02). İncelenen dosyalar: `firebase/firestore.rules`, `firebase/storage.rules`, `firebase/functions/src/*.ts`, `app/lib/data/services/*.dart`, `app/pubspec.yaml`, `app/android/app/src/main/AndroidManifest.xml`, `docs/05-backend/veri-modeli.md`, `docs/kararlar/*`.

## 0. Kapsam ve temel bulgular

- [Doğrulandı] Uygulamada kimlik: Firebase **anonim** oturum (`firebase_auth_repository.dart:24`). Misafir ve çift e-posta, telefon veya Google profili vermez (Karar 003).
- [Doğrulandı] `app/pubspec.yaml` içinde Analytics, Crashlytics, FCM (Messaging) ve App Check paketi **yok**. Ürün tanımında (M12, M17) planlı. Eklendiklerinde bu envanter, gizlilik metinleri ve Play formu güncellenmeli (bkz. §3).
- [Doğrulandı] Android manifestinde yalnızca `INTERNET` izni var. Medya, sistem Fotoğraf Seçici ile seçiliyor (`media_picker.dart`), depolama/kamera/konum izni istenmiyor.
- [Doğrulandı] Firebase bölgesi `europe-west1` (`index.ts:13`, istemci `instanceFor(region: 'europe-west1')`). Firestore/Storage konumu proje ayarındadır; bu repodan doğrulanamaz. DOĞRULA: Firebase Console'da Firestore ve Storage konumu.
- [Varsayım] Hedef pazar yalnızca Türkiye; uygulama AB'de kullanıcıya sunulursa GDPR ayrıca değerlendirilmeli.
- [Bilinmiyor] Kullanıcı yaşı sınırı. Ürün tanımı 18+ davetli varsayıyor ama düğünlerde çocuklar da kod alabilir ve fotoğraflarda çocuklar yer alır. A01 kararı gerekli (bkz. §4).

## 1. Veri envanteri

Sütunlar: Veri | Kaynak / konum | Amaç | Hukuki dayanak önerisi (KVKK m.5) | Hassasiyet | Saklama önerisi | Kim erişir | Yurt dışı aktarım | Silme yöntemi

| # | Veri | Kaynak / konum | Amaç | Dayanak önerisi | Hassasiyet | Saklama önerisi | Kim erişir | Yurt dışı | Silme yöntemi |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **Görünen ad** (1-60 karakter) | Kullanıcı girer; `weddings/{w}/members/{uid}.displayName`; ayrıca her gönderi ve yorumda kopya `authorName` | Düğün içinde kimin paylaştığını göstermek, davetli listesi | m.5/2-c sözleşmenin ifası | Kimlik (genelde gerçek ad) | Üyelik süresince; VARSAYIM: düğün arşiv süresi sonunda (bkz. #4) silinir | Aynı düğünün aktif üyeleri (kural `firestore.rules:107-109`), Lotus yöneticileri | Evet (Google, AB bölgesi) | "Hesabımı sil" üye belgesini, gönderi/yorumları siler (`index.ts:249`, `252-253`). Şikayet kayıtlarında ad yok. |
| 2 | **Anonim kullanıcı kimliği (uid)** | Firebase Auth; tüm belgelerde `authorUid`, `reporterUid`, `uid`, belge kimlikleri | Oturum, yetki, moderasyon, engelleme | m.5/2-c | Çevrim içi tanımlayıcı | Hesap silinene kadar; VARSAYIM: 12 ay hiç kullanılmayan anonim hesaplar otomatik silinir (henüz uygulanmadı) | Sistem; düğün üyeleri uid'yi teknik olarak görebilir (belge alanı) | Evet | `getAuth().deleteUser` (`index.ts:258`). **Eksik:** şikayetlerdeki `reporterUid` silinmiyor (bkz. güvenlik incelemesi G-07). |
| 3 | **Firebase Auth teknik kayıtları** (oluşturma/son giriş zamanı, IP ile ilgili sunucu günlükleri) | Firebase Auth, Google Cloud günlükleri | Hizmetin işletilmesi, güvenlik | m.5/2-f meşru menfaat | Teknik | Google'ın saklama süreleri; DOĞRULA: Cloud Logging saklama ayarı (varsayılan 30 gün) | Google (veri işleyen), Lotus proje yöneticileri | Evet (Google altyapısı, ABD dahil olabilir) | Hesap silmeyle Auth kaydı silinir; günlükler süre sonunda |
| 4 | **Fotoğraf ve video** (yüzler, üçüncü kişiler, çocuklar; olası EXIF/konum meta verisi) | Kullanıcı yükler; Storage `weddings/{w}/posts/{p}/media.*` + Firestore `posts/{p}` | Düğün anılarını kapalı grupta paylaşmak | m.5/2-c (yükleyen için); görüntüdeki üçüncü kişiler için dayanak belirsiz, uzmana sorulmalı | Görsel kişisel veri; çocuk görüntüsü olası. **Yüz tanıma yok** (biyometrik işleme yapılmıyor) | Görüntüleme şu an süresiz (veri modeli "KARAR"). Öneri VARSAYIM: düğünden sonra sözleşmede yazan süre (ör. 12 ay), sonra çifte toplu indirme bildirimi ve silme | Aynı düğünün aktif üyeleri; indirme URL'si olan herkes (bkz. G-04); Lotus proje yöneticileri (konsol) | Evet | Yazar veya sahip silince `onPostDelete` dosyayı siler; hesap silmede yazarın gönderileri silinir (`index.ts:243-247`) |
| 5 | **Gönderi açıklaması** (≤500) | `posts/{p}.caption` | Paylaşım | m.5/2-c | Serbest metin (özel nitelikli veri içerebilir) | #4 ile aynı | Düğün üyeleri | Evet | #4 ile birlikte |
| 6 | **Yorum** (≤500) | `posts/{p}/comments/{c}` | Etkileşim | m.5/2-c | Serbest metin | #4 ile aynı | Düğün üyeleri (gizlenmişse yalnız sahip) | Evet | Hesap silmede collectionGroup sorgusuyla silinir (`index.ts:252-253`) |
| 7 | **Beğeni** | `posts/{p}/likes/{uid}` (uid, createdAt) | Etkileşim, sayaç | m.5/2-c | Düşük | #4 ile aynı | Düğün üyeleri | Evet | Hesap silmede silinir (`index.ts:254-255`) |
| 8 | **Şikayet** | `weddings/{w}/reports/{r}` (reporterUid, hedef türü/kimliği, sebep, zaman) | Play UGC uyumu, moderasyon, kötüye kullanımla mücadele | m.5/2-ç hukuki yükümlülük (Play politikası sözleşmesel) veya m.5/2-f meşru menfaat; uzmana sor | Orta (kimin kimi şikayet ettiği) | VARSAYIM: şikayet sonuçlandıktan sonra 6 ay; sonra anonimleştir (reporterUid kaldır) | Düğün sahibi, Lotus yöneticileri (`firestore.rules:201`, panel `firebase_admin_repository.dart:88`) | Evet | **Şu an hesap silmede silinmiyor/anonimleşmiyor** (G-07) |
| 9 | **Engelleme** | `users/{uid}/blocks/{blockedUid}` | Kullanıcının görmek istemediği kişiyi gizlemek (Play UGC) | m.5/2-c | Düşük | Hesap silinene kadar | Yalnızca engelleyen (`firestore.rules:85-89`) | Evet | Engelleyenin hesabı silinince silinir (`recursiveDelete users/{uid}`). Engellenen silinirse başkalarının listesinde uid kalır (Düşük). |
| 10 | **LCV (katılım yanıtı)**: evet/hayır/belki, kişi sayısı (1-10), not (≤300) | `weddings/{w}/rsvps/{uid}` | Çiftin davetli planlaması | m.5/2-c | Not alanı serbest metin (sağlık/diyet gibi özel nitelikli bilgi yazılabilir) | VARSAYIM: Katılımcı modülü bitişinden 30 gün sonra silinir (henüz uygulanmadı) | Yazan kişi ve düğün sahibi (`firestore.rules:144`), yöneticiler | Evet | Hesap silmede silinir (`index.ts:248`). Öneri: not alanına "sağlık bilgisi yazmayın" uyarısı |
| 11 | **Program/etkinlik ve duyurular** (mekân, adres, harita bağlantısı, duyuru metni, duyuruyu yazan uid) | `events`, `announcements` | Davetlilere bilgi | m.5/2-c (sahip girer) | Adres = etkinlik bilgisi, kişisel veri olabilir | Düğün kaydıyla aynı | Düğün üyeleri | Evet | Hesap silmede **silinmiyor** (düğüne aittir); `authorUid` kalır (Düşük) |
| 12 | **Üyelik kaydı** (rol, durum, katılma zamanı, düğün başlığı kopyası) | `members/{uid}`, `users/{uid}/memberships/{w}` | Erişim kontrolü, "Düğünlerim" | m.5/2-c | Düşük | Üyelik süresince | Kullanıcı, sahip, yöneticiler | Evet | Hesap silmede silinir |
| 13 | **Düğün kaydı** (çift adlarını içeren başlık, sözleşme no, modül süreleri) | `weddings/{w}` | Hizmetin kurulması | m.5/2-c (Lotus–çift sözleşmesi) | Kimlik (çift adları) | Sözleşme + VARSAYIM: 10 yıl ticari kayıt yükümlülüğü sözleşme belgesi için (uygulama verisi için değil); DOĞRULA hukukçu | Üyeler (başlık), yöneticiler | Evet | Yönetici süreciyle; **şu an düğün silme fonksiyonu yok** |
| 14 | **Davet kodları** | `codes/{code}`, `private/invite` | Kapalı erişim | m.5/2-c | Erişim sırrı | Düğün kapanana kadar; öneri: arşiv süresi bitince pasif | Sunucu; çift ve yöneticiler | Evet | Düğün silme sürecinde |
| 15 | **Hatalı kod denemesi sayacı** | `joinAttempts/{uid}` (pencere başlangıcı, sayı) | Kaba kuvvet koruması | m.5/2-f | Düşük | 1 saat pencere; öneri: TTL ile 24 saatte sil | Yalnız sunucu | Evet | Hesap silmede silinir (`index.ts:257`) |
| 16 | **Yönetici (Lotus ekibi) e-postası ve Google profili** | Firebase Auth (Google sağlayıcı); panel `users/{uid}.email` olabilir | Yönetim paneline giriş, yetki | m.5/2-c (iş sözleşmesi) / m.5/2-f | İletişim | Görev süresince; ayrılınca hesap ve `admin` yetkisi kaldırılır (**yetki kaldırma fonksiyonu yok**, G-09) | Yöneticiler, proje sahibi | Evet | Elle (Console). Bu veri çalışan verisidir; çalışan aydınlatma metni ayrı hazırlanmalı. |
| 17 | **Cihaz/teknik veriler (planlı)**: Crashlytics çökme kaydı, Analytics olayları ve reklam/uygulama örnek kimliği, FCM token | Henüz kodda yok | Kararlılık, ürün ölçümü, bildirim | Crashlytics: m.5/2-f; Analytics: açık rıza veya meşru menfaat (tartışmalı, uzmana sor); FCM: m.5/2-c | Cihaz tanımlayıcı | Crashlytics 90 gün (DOĞRULA), Analytics en kısa seçenek (2 ay, DOĞRULA) | Google | Evet (ABD dahil) | Eklenince tanımlanacak |
| 18 | **Destek/silme talebi e-postası** (web hesap silme yolu) | Kullanıcı e-postası, Lotus gelen kutusu | Talebin yerine getirilmesi | m.5/2-ç (KVKK m.11-13 başvurusu) | İletişim | VARSAYIM: talep kapandıktan sonra 1 yıl (ispat), sonra silinir | Lotus destek | E-posta sağlayıcısına bağlı | Elle |

## 2. Yurt dışına aktarım notu (KVKK m.9)

- [Doğrulandı] Hizmet Google Firebase/Google Cloud üzerinde, `europe-west1` (Belçika) bölgesinde çalışıyor. Bu, verinin **Türkiye dışına aktarılması** demektir. Bölge seçimi aktarımı ortadan kaldırmaz.
- [Varsayım] Google'ın destek, güvenlik ve bazı yönetim verilerini ABD dahil başka ülkelerde işleyebileceği; Auth gibi bazı Firebase hizmetlerinin bölge seçimine bağlı olmadığı. DOĞRULA: Firebase "Privacy and Security" ve veri konumu sayfaları.
- DOĞRULA (hukukçu): 6698 sayılı Kanun m.9'un 2024 değişikliği sonrası metni. Yeterlilik kararı yoksa uygun güvencelerden biri (Kurul'un ilan ettiği standart sözleşme vb.) ve gerekiyorsa sözleşmenin imzadan sonra 5 iş günü içinde Kurum'a bildirimi. Google'ın KVKK standart sözleşmesi sunup sunmadığı **bilinmiyor**. Bu oturumda birincil kaynaktan doğrulama yapılmadı.
- Açık rıza, m.9 kapsamında ancak "arızi" aktarımlar için öngörülür; sürekli hizmet aktarımına dayanak yapılması önerilmez (uzman görüşü gerekli).

## 3. Google Play Veri Güvenliği formu karşılığı

Durum: **Taslak dayanak**, form doldurulmadı (A09 işi). DOĞRULA: Play Console'daki güncel kategori adları. "Toplanır" = cihazdan geliştiriciye (Firebase dahil) aktarılır.

| Play veri türü | Toplanıyor mu | Paylaşılıyor mu | Zorunlu/isteğe bağlı | Amaç (Play) | Dayanak (kod/akış) | Doğrulayan | Tarih |
|---|---|---|---|---|---|---|---|
| Kişisel bilgiler > Ad | Evet | Hayır (Firebase veri işleyen sayılır, DOĞRULA) | Zorunlu | Uygulama işlevi | `joinWithCode` displayName, `index.ts:57`, `119` | A07 R14 (kod okuması) | 2026-12-02 |
| Kişisel bilgiler > Kullanıcı kimlikleri | Evet (anonim uid) | Hayır | Zorunlu | Uygulama işlevi, hesap yönetimi, dolandırıcılık önleme | `signInAnonymously`, tüm belgeler | A07 R14 | 2026-12-02 |
| Kişisel bilgiler > E-posta | **Uygulamada hayır** (yalnız yönetim paneli, web, Play kapsamı dışı) | — | — | — | Karar 003; app/lib içinde e-posta yalnız `admin/` altında | A07 R14 | 2026-12-02 |
| Fotoğraflar ve videolar | Evet | Hayır | İsteğe bağlı (paylaşmadan da kullanılabilir) | Uygulama işlevi | `firestore_memories_repository.dart:69-110` | A07 R14 | 2026-12-02 |
| Uygulama etkinliği > Diğer kullanıcı tarafından oluşturulan içerik (yorum, açıklama, LCV notu) | Evet | Hayır | İsteğe bağlı | Uygulama işlevi | `addComment`, `saveRsvp` | A07 R14 | 2026-12-02 |
| Uygulama etkinliği > Uygulama etkileşimleri (beğeni, LCV yanıtı) | Evet | Hayır | İsteğe bağlı | Uygulama işlevi | `setLiked`, `saveRsvp` | A07 R14 | 2026-12-02 |
| Konum | **Hayır, ancak** medya meta verisinde GPS olabilir; temizleme kodu yok (G-08). Temizlenene kadar "Fotoğraflar" altında açıklanmalı ya da EXIF temizlenmeli | — | — | — | `upload()` dosyayı olduğu gibi yükler | A07 R14 | 2026-12-02 |
| Uygulama bilgileri ve performans (çökme, tanılama) | Şu an hayır; Crashlytics eklenince Evet | — | — | Analiz | pubspec'te yok | A07 R14 | 2026-12-02 |
| Cihaz veya diğer kimlikler | Şu an hayır; FCM/Analytics eklenince Evet | — | — | — | pubspec'te yok | A07 R14 | 2026-12-02 |
| Veri aktarımda şifreleniyor mu | Evet (Firebase SDK'ları HTTPS/TLS) | | | | Firebase SDK varsayılanı | Varsayım, test edilmedi | 2026-12-02 |
| Kullanıcı veri silinmesini isteyebilir mi | Evet: uygulama içi + web sayfası | | | | `deleteAccount`, `firebase/yasal/hesap-silme.html` | A07 R14 | 2026-12-02 |
| Hesap oluşturma | Play'in "hesap" tanımı: anonim hesap + kalıcı içerik var; DOĞRULA: anonim hesaplarda da web silme bağlantısının zorunlu sayıldığı. Önerimiz bağlantıyı vermek | | | | | | |

## 4. Açık kararlar (A01 / Can)

1. **Yaş sınırı:** Kullanım koşulları taslağında "13 yaş altı kullanamaz, 13-18 arası veli izniyle" yerine **18 yaş altı hesap açmaz, çocuklar ancak velisinin cihazından** önerildi [Öneri]. Çocuk verisi toplama kararı insan kararıdır.
2. **Düğün sonrası saklama süresi:** şu an süresiz. Öneri: sözleşmede yazılı süre (TAHMİN 12 ay) + silmeden 30 gün önce çifte bildirim.
3. **Düğün silme akışı:** yok. Çift veya Lotus düğünü silmek istediğinde tüm davetli içeriği silinmeli; fonksiyon yazılmalı (A06).
4. **Hesabı silen düğün sahibinin içeriği ve düğünün sahipsiz kalması.**
5. **Analytics/Crashlytics** eklenecekse rıza ekranı gerekip gerekmediği (uzman).
