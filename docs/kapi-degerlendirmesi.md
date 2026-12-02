# Murevet · G0–G6 kapı değerlendirmesi ve eksik listesi

Proje: PRJ-MUREVET · Sürüm 1.0 · Tarih 2026-12-02 · Hazırlayan: A01 (R01 koordinatör) · Güvenlik/KVKK katkısı: A07 (R13/R14) · Karar: Can

> Kapsam: repo ana dalı ve açık PR'lar (#2, #4–#9), proje klasörü (`ajan-ekibi/`, `marka/`), önceki thread'ler (ürün tanımı, MVP kapsamı, logo, ana modüller). Bu değerlendirme kod ve belge okumasına, otomatik testlere ve CI'ya dayanır. Gerçek kullanıcı görüşmesi, cihaz testi veya saha testi **yapılmadı**; bunlar aşağıda açıkça "kanıt yok" diye işaretli.

## Özet

| Kapı | Durum | Kanıt | Eksik |
|---|---|---|---|
| **G0 Fikir** | ✅ Geçti | Ürün tanımı, Can'ın kararları (konum, gelir, isim, hesap) | – |
| **G1 Problem/pazar** | ⚠️ Kısmi | Pazar raporu (masa başı, kaynaklı) | Gerçek çift/davetli görüşmesi yok. Önceden yazılmış eşik yok. Simülasyon G1 kanıtı sayılmaz. |
| **G2 MVP ve tasarım** | ⚠️ Kısmi | MoSCoW MVP, karar kayıtları 001–004, logo (B revize), web önizleme | Ekran spesifikasyonları ve tasarım sistemi belgesi yok (`docs/03-tasarim` boş). Prototip gerçek kullanıcıyla denenmedi. Ölçüm planı yok. |
| **G3 Teknik fizibilite** | ✅ Büyük ölçüde | Flutter + Firebase çalışıyor (murevet-dev, europe-west1), veri modeli, kurallar, 9 fonksiyon, emülatör testleri, tehdit modeli (A07) | Maliyet tahmini ve bütçe uyarısı yok. Teknoloji kararı (001) "Önerildi" durumunda, Can'ın onayı bekleniyor. |
| **G4 Geliştirme ve beta** | 🟡 Devam ediyor | Kritik akışlar kodda ve testli (28 Flutter + 37 backend testi), CI yeşil, Android APK CI'da derleniyor | Gerçek cihaz testi yok. FCM bildirimleri (M12) yok. Crashlytics/Analytics (M17) yok. Güvenlik bulguları G-01 (Yüksek) ve 8 Orta açık. Kapalı test kanalı yok. |
| **G5 Yayın** | ⛔ Başlamadı | Yasal metin taslakları (`firebase/yasal/`), veri envanteri | Hukukçu onayı, yükleme anahtarı, AAB, mağaza listesi ve görseller, Veri Güvenliği formu, kapalı test (testçi sayısı ve gün şartı, DOĞRULA), demo kodu, App Check. |
| **G6 İşletim** | ⛔ Başlamadı | – | Metrik sözlüğü, destek kanalı, izleme ve uyarılar. |

**A01 önerisi:** Uygulama **kapalı deneme (iç test)** için kullanılabilir durumda. Gerçek bir düğünde kullanmadan önce: G-01 düzeltmesi (App Check), yasal sayfaların yayını ve en az bir telefonda uçtan uca deneme. Play'e çıkış için G1 (en az 5 çift görüşmesi) ve G5 listesi gerekir.

## MVP "Must" listesi: gerçekleşme

| # | Özellik | Durum | Not |
|---|---|---|---|
| M0 | Ön modül (kodsuz kullanıcı sadece tanıtım + "Kodum var") | ✅ | Logo ve marka renkleri bu PR'da eklendi |
| M1 | Giriş: kod + ad, hesap yok (Karar 003) | ✅ | Anonim Firebase oturumu |
| M2 | Yönetim paneli | ✅ | https://murevet-dev.web.app, Google girişi, yalnızca yöneticiler |
| M3 | Etkinlikler | ✅ | Modül A (program) |
| M4 | Çift kodu / davetli kodu, QR, bağlantı | ✅ | QR ve davet bağlantısı bu PR'da eklendi (`/katil.html` sayfası). Uygulama içi QR okutma yok: telefon kamerası QR'ı okuyup bağlantıyı açar |
| M5 | Kodla katılım, bağlantıdan otomatik doldurma | ✅ | `murevet://app/join?code=…` bu PR'da eklendi. Play kurulumundan sonra kodu otomatik doldurma (deferred link) yok: kullanıcı kodu bir kez yazar |
| M6 | Foto/video paylaşımı | ✅ | Modül B |
| M7 | Düğün akışı | ✅ | |
| M8 | Beğeni ve yorum | ✅ | |
| M9 | Toplu indirme | ➖ | Arşiv modülüne taşındı (Can) |
| M10 | Roller, onaysız katılım (Karar 004), davetli çıkarma | ✅ | Çift kodu yenileme yok (G-09) |
| M11 | Moderasyon: şikayet, engelleme, gizleme, içerik kuralları | ✅ | Paylaşırken içerik kuralları bildirimi bu PR'da eklendi |
| M12 | Bildirimler (FCM) | ❌ | Sonraki iş. Sunucu fonksiyonu + bildirim izni gerekir |
| M13 | Hesap silme (uygulama içi + web) | 🟡 | Uygulama içi var; web sayfası taslağı `hesap-silme.html`. Eksikler G-07 |
| M14 | Yasal ekranlar | 🟡 | Bağlantılar bu PR'da çalışır hale geldi; metinler taslak, hukukçu onayı yok |
| M15 | Türkçe arayüz | ✅ | |
| M16 | Modül ve süre yetkileri (sunucuda) | ✅ | Güvenlik kurallarında `request.time` ile |
| M17 | Crashlytics + Analytics | ❌ | Sonraki iş. Crashlytics Gradle eklentisi ve KVKK rıza kararı gerekir (A07 madde 7) |

## Bu PR'da kapatılan eksikler

1. Altı zincirli PR (#4–#9) ve ürün belgesi PR'ı (#2) tek dalda birleştirildi; Can'ın sırayla birleştirmesi gerekmiyor.
2. Uygulama ikonu ve ön modül logosu (B revize, lacivert + altın, "EVET" kırmızı); tema marka renklerine geçti.
3. Yasal bağlantılar çalışıyor (G-02 kapandı); yasal sayfa taslakları ve hesap silme sayfası (A07).
4. Davet bağlantısı + QR (panel), Android derin bağlantı.
5. Yükleme anahtarı için imzalama yapılandırması (`key.properties`, repoya girmez).
6. CI'da Android APK derlemesi ve indirilebilir çıktı.
7. Karar kaydı numara çakışması düzeltildi (003 misafir girişi, 004 onay adımı).
8. Ürün tanımı M1/M10 kararlara göre güncellendi.
9. Veri envanteri ve güvenlik incelemesi (`docs/07-guvenlik/`).

## Açık güvenlik bulguları (A07, ayrıntı `docs/07-guvenlik/guvenlik-incelemesi.md`)

- **Yüksek G-01:** kod deneme sınırı yeni anonim oturumla aşılabiliyor; App Check yok. Gerçek düğün öncesi kapatılmalı.
- **Orta:** G-03 çıkarılan davetli geri girebilir · G-04 medya bağlantıları çıkarmadan sonra da çalışır · G-05 yükleme kotası yok · G-06 yazar adı taklidi · G-07 hesap silme eksikleri · G-08 EXIF/GPS temizlenmiyor · G-09 çift kodu yenilenemiyor · G-10 yönetici iz kaydı yok.

## Can'ın kararı gereken konular

1. Teknoloji kararı 001'i (Flutter + Firebase) kabul et.
2. Yaş sınırı, düğün sonrası saklama süresi (öneri 12 ay), G-03'ün risk kabulü (A07).
3. `com.murevet.app` uygulama kimliği kesin mi (Play'e ilk yüklemeden sonra değişmez).
4. Sonraki sıra önerisi: (a) App Check + G-01, (b) FCM bildirimleri, (c) Crashlytics, (d) G1 görüşmeleri.
