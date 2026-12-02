# Can için adımlar (bizim yapamadıklarımız)

Tarih: 2026-12-02 · Hazırlayan: A01 · Sıra önem sırasıdır.

## 1. Deneme APK'sını telefona kur (5 dk)
1. Thread'de paylaşılan `murevet-deneme.apk` dosyasını Android telefona indir (ya da GitHub'da PR > Checks > CI > "murevet-android-apk").
2. Dosyayı aç; telefon "bilinmeyen kaynak" izni isterse bu seferlik izin ver.
3. Uygulamayı aç, **Kodum var**'a dokun, panelden aldığın davetli kodunu ve adını yaz.

Not: Bu APK debug anahtarıyla imzalı. Telefona kurulur, **Play'e yüklenemez**.

## 2. Telefonda girişin çalışması için SHA parmak izleri (10 dk)
Anonim giriş genelde parmak izi istemez, ama App Check (adım 4) ve ileride Play sürümü ister.
1. Firebase Console > murevet-dev > Proje ayarları > Android uygulaması `com.murevet.app` > **Parmak izi ekle**.
2. Yükleme anahtarını oluşturunca (adım 5) onun SHA-1 ve SHA-256'sını, Play'e yükleyince Play Console > Uygulama bütünlüğü'ndeki **uygulama imzalama anahtarı** parmak izlerini ekle.

## 3. Yasal sayfaları ve davet sayfasını yayınla (5 dk)
Cloud Shell'de (önceki gibi): `git pull` sonra `bash scripts/cloudshell-deploy.sh panel`
Bu, paneli ve `murevet-dev.web.app/yasal/*.html` ile `murevet-dev.web.app/katil.html` sayfalarını yükler. Önce yasal sayfalardaki **[DOLDURULACAK]** alanlarını (şirket adresi, MERSİS, iletişim e-postası) bize ilet ya da düzenle.

## 4. App Check'i aç (güvenlik bulgusu G-01, 15 dk)
Firebase Console > App Check > Android uygulaması > **Play Integrity** sağlayıcısını kaydet. Sonra bize haber ver; uygulamaya ve fonksiyonlara zorlamayı biz ekleriz. (Play Integrity, uygulama Play'de en az kapalı testte olunca tam çalışır.)

## 5. Yükleme anahtarı oluştur (Play için, 10 dk, kendi bilgisayarında)
```
keytool -genkey -v -keystore murevet-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
`app/android/key.properties` dosyasını oluştur (repoya **girmez**):
```
storeFile=/tam/yol/murevet-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```
Sonra `cd app && flutter build appbundle` → `build/app/outputs/bundle/release/app-release.aab`. Anahtarı ve şifreyi güvenli bir yerde yedekle; kaybolursa güncelleme yüklenemez.

## 6. Bütçe uyarısı ve API anahtarı kısıtlaması (10 dk)
- Google Cloud Console > Faturalandırma > Bütçeler: aylık ör. 500 TL bütçe, %50/%90/%100 e-posta uyarısı.
- APIs & Services > Credentials: Android anahtarını `com.murevet.app` + SHA-1'e, web anahtarını `murevet-dev.web.app` ve `murevet-dev.firebaseapp.com` alanlarına kısıtla.

## 7. Hukukçu incelemesi
`firebase/yasal/` sayfaları ve `docs/07-guvenlik/veri-envanteri.md` içindeki 8 madde (yurt dışı aktarım, saklama süreleri, yaş sınırı, VERBİS). Bunlar Play'e çıkmadan önce şart.

## 8. Play Console (sonra, uygulama hazır olunca)
Lotus Sport Teknoloji hesabında yeni uygulama, kapalı test kanalı, Veri Güvenliği formu (dayanak: veri envanteri), inceleme ekibi için demo davetli kodu. Gönderim yalnızca senin onayınla.
