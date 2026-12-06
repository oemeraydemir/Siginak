# Uygulama İkonu Oluşturma Rehberi

Şu an uygulama varsayılan Flutter ikonunu kullanıyor. Play Store'da profesyonel
görünmek için özel bir ikon **zorunlu**. `pubspec.yaml`'a `flutter_launcher_icons`
paketini ekledim — tek bir görsel yükleyip komut çalıştırman yeterli, tüm
Android boyutları (mdpi→xxxhdpi) otomatik üretilir.

---

## Adım 1 — İkon Tasarımı Yaptır

Aşağıdaki araçlardan biriyle **1024×1024px, şeffaf arka planlı PNG** üret:

| Araç | URL | Not |
|---|---|---|
| Canva | canva.com | Ücretsiz, "App Icon" şablonları var |
| Figma | figma.com | Ücretsiz, tam kontrol |
| Midjourney / DALL-E | — | AI ile üretim, prompt aşağıda |

### AI ile ikon üretmek istersen, bu prompt'u kullan:

```
Minimalist app icon for a survival/emergency preparedness app called "Sığınak" 
(meaning "shelter" in Turkish). A stylized shield icon with a subtle house/roof 
shape integrated inside, symbolizing protection and home safety. 
Dark navy background (#0D1117), amber/gold accent color (#FFB300) for the shield 
outline. Flat design, no text, no gradients except a subtle glow. 
Square canvas, 1024x1024px, centered icon with padding, transparent or solid 
dark background. Professional, trustworthy, minimal — similar style to 
Signal or ProtonVPN app icons.
```

---

## Adım 2 — Dosyaları Yerleştir

İki dosya hazırla:
```
assets/icon/app_icon.png              ← Ana ikon (arka planlı, 1024x1024)
assets/icon/app_icon_foreground.png   ← Sadece şekil, şeffaf arka plan (adaptive icon için)
```

Basit başlamak istersen ikisi de aynı dosya olabilir.

---

## Adım 3 — Otomatik Üret

```powershell
flutter pub get
flutter pub run flutter_launcher_icons
```

Bu komut `android/app/src/main/res/mipmap-*/ic_launcher.png` dosyalarının
hepsini otomatik olarak yeni ikonla değiştirir — manuel kopyalama gerekmez.

---

## Adım 4 — Doğrula

```powershell
flutter clean
flutter run
```

Cihazda uygulama ikonunu kontrol et.

---

## Play Store İçin Ekstra Görsel Gereksinimleri

İkondan ayrı olarak, Play Console'a yüklerken bunlar da gerekli:

| Görsel | Boyut | Zorunlu mu |
|---|---|---|
| Feature Graphic | 1024×500px | Evet |
| Screenshots (telefon) | min 2, max 8 | Evet |
| Screenshots (tablet) | opsiyonel | Hayır |

Ekran görüntülerini gerçek cihazdan `flutter run` sonrası alabilirsin —
ana ekran, Pro paywall, bir rehber detayı gibi 4-6 farklı ekran önerilir.
