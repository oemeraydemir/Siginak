# Play Store Görsel Varlıkları

## Kullanılabilir
| Dosya | Alan |
|---|---|
| `play_store_icon_512.png` | Store listing → App icon (512×512) |
| `feature_graphic_1024x500.png` | Store listing → Feature graphic |

Özellik grafiğinde yalnızca doğrulanmış ifadeler var: hesap gerekmez, reklam yok,
TR·EN·DE. ("AES-256" ve "%100 offline" ifadeleri kaldırıldı: şifreleme yalnızca
günlük girişleri kapsıyor, online radyo ve satın alma internet kullanıyor.)

## YÜKLEME — eski mockup'lar
`screenshot_1_home.png` … `screenshot_4_family.png` gerçek cihazdan alınmış
görüntüler DEĞİL, eski bir sürümün elle çizilmiş mockup'larıdır. Güncel uygulamayı
(yeni kategoriler, değişen ekranlar) yansıtmazlar. Mağazaya yüklemeyin ve silin:

```powershell
Remove-Item docs\store_assets\screenshot_*.png
```

## Gerçek ekran görüntüleri nasıl alınır
1. `flutter run --release` ile emülatörde veya gerçek cihazda çalıştırın.
2. Önce uygulamayı TR dilinde, sonra EN/DE için ayrı alın (mağaza dillerine göre).
3. Şu ekranları çekin: Ana ekran, İlk Yardım (kategori listesi), bir ilk yardım adımı
   (ör. kalp masajı), Afet Protokolleri, Aile Planı (örnek/uydurma kişilerle),
   Pro ekranı (fiyatlar gerçek olmalı).
4. Kişisel veri, gerçek telefon numarası veya gerçek kan grubu görünmesin.
5. Çekim: `adb exec-out screencap -p > shot_1.png`
6. Play Console: en az 2, en fazla 8 telefon ekran görüntüsü; 16:9–9:16 oran.

Ekran görüntüleri üzerine yazı/çerçeve eklerseniz, yazılanlar uygulamada gerçekten
var olan özellikleri anlatmalıdır.
