# Karar 004: Katılımda onay adımı kaldırıldı
Tarih: 2026-11-28 · Durum: Kabul edildi · Karar veren: Can

## Bağlam
Önizlemede sahip kodu, davetli kodu ve sahip onayı birlikte kafa karıştırdı: misafir koduyla giren kişi "Onay bekleniyor"da kaldı, onay ekranı yalnızca sahibe göründüğü için kimse onu açamadı. Can modülün sadeleşmesini istedi.

## Karar
- Kod tek kapıdır. Davetli koduyla gelen herkes onay beklemeden düğüne girer.
- İki kod kalır ama adları netleşti: **Çift kodu** (yalnızca gelin ve damat, düğünü yönetir) ve **Davetli kodu** (herkesle paylaşılır). Uygulamada tek bir "Kodum var" alanı var; kodun türü rolü kendiliğinden belirler.
- Panelden "onay" ayarı kaldırıldı. Eski sürümden kalan "onay bekleyen" kayıtlar kodla tekrar gelince açılır.
- İstenmeyen kişiye karşı sahip yine Davetliler ekranından kişiyi çıkarabilir veya davetli kodunu yenileyebilir.

## Sonuçları
- `requireApproval` alanı veride kalır ama hep `false` yazılır.
