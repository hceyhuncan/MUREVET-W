# Karar 003: Misafirler hesap açmadan, kod ve adla katılır
Tarih: 2026-11-28 · Durum: Kabul edildi · Karar veren: Can

## Bağlam
İlk sürümde misafir, kodu girdikten sonra Google hesabıyla giriş yapıyordu. Can'ın değerlendirmesi: etkinlik genelde bir gün açık kalıyor; herkesin e-posta ve Google profilini toplamak gereksiz veri depolamak demek ve KVKK yükü getiriyor.

## Seçenekler
| Seçenek | Artı | Eksi | Maliyet |
|---|---|---|---|
| Google girişi | Cihaz değişse de erişim sürer | E-posta ve profil toplanır, KVKK yükü, ek adım | SHA-1 ve OAuth kurulumu |
| Kod + ad, arka planda anonim oturum | Kişisel veri yalnızca görünen ad; tek adım | Uygulama silinir veya cihaz değişirse eski hesaba dönülemez; aynı kodla yeniden katılınır ama eski paylaşımlar yeni kimliğe bağlanmaz | Yok |

## Karar
Misafir ve düğün sahibi uygulamada yalnızca kod ve adını yazar. Uygulama Firebase'de anonim oturum açar; şikayet, engelleme, moderasyon ve "Hesabımı sil" bu kimliğe bağlı çalışır. Uygulamada "Çıkış yap" kaldırıldı, çünkü anonim oturumdan çıkış erişimi kalıcı olarak kaybettirir. Yönetim paneli (Lotus ekibi) Google girişiyle kalır.

## Sonuçları
- Veri envanterinden e-posta ve Google profili çıkar; KVKK aydınlatma metni buna göre güncellenmeli (hukuki taslak).
- Android sürümü için Google girişi SHA-1 kaydı gerekmez.
- Etkinlikten sonra buluta erişim aynı cihazda sürer. VARSAYIM: Cihaz değişikliğinde erişimi geri vermek ileride istenirse, düğün sahibinin onayıyla yeniden katılım yeterli kabul edildi.
- Firebase Authentication'da "Anonim" sağlayıcı açık olmalı.
