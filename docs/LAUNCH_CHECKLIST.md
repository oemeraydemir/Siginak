# 🚀 Sığınak — Play Store Yayın Checklist'i

Bu, uygulamayı Play Store'a yüklemeden önce sırayla yapman gereken her şeyin
tam listesi. Yukarıdan aşağı ilerle.

---

## 1️⃣ Teknik Hazırlık

- [ ] `flutter pub get` çalıştırıldı (yeni paketler: in_app_review, share_plus, flutter_launcher_icons)
- [ ] `flutter analyze` → 0 hata, 0 uyarı
- [ ] `flutter clean && flutter run` → uygulama sorunsuz açılıyor
- [ ] Fiziksel cihazda test edildi (emülatör değil — BLE, kamera flaşı, titreşim gerçek donanım ister)

## 2️⃣ İmzalama (Signing)

- [ ] Keystore oluşturuldu:
  ```powershell
  keytool -genkey -v -keystore siginak-release.jks -alias siginak -keyalg RSA -keysize 2048 -validity 10000
  ```
- [ ] `android/key.properties.template` → `android/key.properties` olarak kopyalandı ve dolduruldu
- [ ] `android/key.properties` `.gitignore`'da (zaten ekli, kontrol et)
- [ ] Release build test edildi:
  ```powershell
  flutter build appbundle --release
  ```

## 3️⃣ İkon ve Görseller ✅ TAMAMLANDI

- [x] Uygulama ikonu üretildi ve tüm Android yoğunluklarına yerleştirildi (mdpi→xxxhdpi + adaptive icon)
- [x] Native açılış ekranı (splash screen) markalı hale getirildi — ikon artık siyah ekran yerine görünüyor
- [x] Feature Graphic (1024×500px) üretildi → `docs/store_assets/feature_graphic_1024x500.png`
- [x] 4 Play Store ekran görüntüsü üretildi → `docs/store_assets/screenshot_*.png`
- [ ] (Önerilen) Gerçek cihazdan ek ekran görüntüleri al — `docs/store_assets/README.md` içinde talimat var
- [ ] (Opsiyonel, yüksek etki) Play Store önizleme videosu → `docs/marketing_ai_prompts.md`

## 4️⃣ Yasal Sayfalar (Web'de Yayınla)

- [ ] `docs/privacy_policy.html` → bir URL'de canlı (GitHub Pages önerilir, ücretsiz)
- [ ] `docs/terms_of_service.html` → aynı şekilde canlı
- [ ] Her iki URL de Play Console'a girildi

### GitHub Pages ile ücretsiz yayınlama (5 dakika):
```powershell
# Yeni bir GitHub repo oluştur: siginak-legal
# docs/privacy_policy.html ve terms_of_service.html dosyalarını index.html olarak commit et
# Settings → Pages → Deploy from branch → main → / (root)
# URL: https://<kullanıcı-adın>.github.io/siginak-legal/privacy_policy.html
```

## 5️⃣ Google Play Console Kurulumu

- [ ] Play Console hesabı açıldı (tek seferlik $25 kayıt ücreti)
- [ ] Yeni uygulama oluşturuldu: "Sığınak"
- [ ] **In-app products** oluşturuldu → `docs/play_store_listing.md` içindeki ID'lerle:
  - [ ] `siginak_pro_lifetime` (one-time product)
  - [ ] `siginak_pro_yearly` (subscription)
- [ ] **Data Safety** formu dolduruldu → `docs/play_store_data_safety.md` takip et
- [ ] **Content Rating** anketi tamamlandı
- [ ] **Store Listing** metni girildi → `docs/play_store_listing.md`'den kopyala (TR/EN/DE)
- [ ] Privacy Policy ve Terms URL'leri girildi

## 6️⃣ İlk Yükleme

- [ ] `flutter build appbundle --release` ile `.aab` dosyası üretildi
- [ ] Play Console → Production (veya önce Internal Testing) → Create release
- [ ] `.aab` dosyası yüklendi
- [ ] Release notes yazıldı (TR/EN/DE — kısa "İlk sürüm" yeterli)

## 7️⃣ İnceleme Öncesi Son Kontrol

- [ ] Uygulama gerçek cihazda satın alma akışını test etti (İnternal Testing kanalıyla test satın alma yapılabilir)
- [ ] 7 günlük deneme süresi doğru çalışıyor (`WelcomeProScreen` → `startFreeTrial()`)
- [ ] Paylaşım butonu çalışıyor (Settings → Sığınak'ı Paylaş)
- [ ] Bizi Değerlendir butonu Play Store'u açıyor

## 8️⃣ Yayın Sonrası (İlk Hafta)

- [ ] Play Console → Statistics'ten indirme/yorum takibi başlat
- [ ] İlk kullanıcı yorumlarına yanıt ver (Play Console → Reviews)
- [ ] `docs/play_store_listing.md` içindeki ASO anahtar kelimelerini gerekirse ayarla

---

## 💰 Gelir Modeli Özeti

| Katman | Fiyat | Özellikler |
|---|---|---|
| **Ücretsiz** | $0 | Tüm rehberler + 3 aile üyesi + 5 günlük giriş |
| **7 Gün Deneme** | $0 | Tüm Pro özellikler, kredi kartı gerekmez |
| **Yıllık Pro** | ~$1.99/yıl | Sınırsız her şey |
| **Ömür Boyu Pro** | ~$4.99 | Sınırsız her şey, tek seferlik |

**Bu sürümde eklenen gelir artırıcı özellikler:**
1. 7 günlük ücretsiz deneme (kredi kartsız) — dönüşüm oranını doğrudan artırır
2. Onboarding sonrası "Pro'yu Tanı" ekranı — değeri erken gösterir
3. Deneme süresi geri sayım banner'ı — aciliyet yaratır (loss aversion)
4. Akıllı değerlendirme isteme sistemi — Play Store sıralamasını organik yükseltir
5. "Sığınak'ı Paylaş" — ücretsiz viral kullanıcı kazanımı
