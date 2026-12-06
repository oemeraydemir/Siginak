# Satış Artırıcı Görsel/Video — AI Üretim Promptları

Bu dosyadaki her şey **video veya ses** içeriyor — benim üretemediğim tek
kategori bu (statik görsel/ikon/ekran görüntüsünü zaten `store_assets/`
klasöründe üretip teslim ettim). Aşağıdaki promptları kopyala-yapıştır ile
kullan.

---

## 1. Play Store Önizleme Videosu (30 saniye) — EN YÜKSEK ETKİ

Play Store'da video preview olan uygulamalar, olmayanlara göre **%20-30 daha
yüksek dönüşüm** oranına sahiptir (Google'ın kendi verileri). Bu tek başına
satış sayını doğrudan etkileyen en değerli eksik parça.

### Araç: [Runway ML Gen-3](https://runwayml.com) veya [Pika Labs](https://pika.art)

**Sahne 1 (0-5sn) — Prompt:**
```
A smartphone screen glowing in a dark room during a power outage, showing 
a minimalist shield-shaped app icon in amber/gold color on black background. 
Cinematic, dramatic lighting, single candle visible in background, 
slow zoom in on phone screen. Mood: tense but reassuring.
```

**Sahne 2 (5-15sn) — Prompt:**
```
Screen recording style animation of a mobile app interface: dark theme UI 
with amber accent colors, cards sliding in showing icons for medical cross, 
family, tools. Smooth scroll animation, modern minimal app design, 
finger tap interactions visible. Professional app demo style.
```

**Sahne 3 (15-25sn) — Prompt:**
```
Split screen: left side shows a person calmly following step-by-step 
first aid instructions on their phone during an emergency, right side 
shows the same interface with animated diagrams. Warm, competent, 
reassuring mood. Documentary style realism.
```

**Sahne 4 (25-30sn) — Prompt:**
```
Phone screen showing app logo "Sığınak" with tagline "Offline. Güvenli. 
Hazır." fading in, amber shield icon pulsing gently, dark background. 
Clean, confident closing shot, text legible and centered.
```

### Alternatif — Kendi Ekran Kaydınla (Ücretsiz, Daha Gerçekçi)

```powershell
# Gerçek cihazda ekran kaydı al (Android yerleşik özellik)
# Ayarlar > Ekran Kaydı, veya:
adb shell screenrecord /sdcard/demo.mp4
# 30 saniye uygulamada gezin: Ana ekran → Rehber aç → Adım ilerlet → Paywall göster
adb pull /sdcard/demo.mp4
```
Sonra [CapCut](https://capcut.com) (ücretsiz) ile üstüne müzik + geçiş ekle.

---

## 2. Sosyal Medya Lansman Görselleri (Instagram/TikTok)

Satış için organik trafik çekmek üzere. Prompt'lar [Midjourney](https://midjourney.com)
veya [Ideogram](https://ideogram.ai) için optimize edildi (bunlar metin
render etmede daha başarılı).

### Instagram Post — Kare (1080×1080)
```
App promotion graphic, dark navy background (#0D0D0D), centered amber 
shield-with-house icon glowing softly, bold white text "AFETE HAZIR MISIN?" 
top third, smaller amber text "İnternetsiz. Şifreli. Ücretsiz indir." 
bottom third, minimal modern design, high contrast, mobile-app-ad aesthetic 
similar to Signal or 1Password marketing style. Square 1:1 ratio.
```

### Instagram Story (1080×1920)
```
Vertical mobile story ad, dark background with subtle amber grid pattern, 
phone mockup showing app screenshot tilted slightly, bold headline text 
"7 Gün Ücretsiz Dene" at top, swipe-up style CTA button at bottom saying 
"Şimdi İndir", amber and white color scheme on black, premium tech-product 
aesthetic. Vertical 9:16 ratio.
```

### TikTok/Reels Kapak Görseli (1080×1920)
```
Dramatic vertical thumbnail for a survival app video, dark moody lighting, 
silhouette of a hand holding a glowing phone in the dark, shield icon 
visible on screen, bold impact-style text overlay "Elektrik Kesilirse Ne 
Yaparsın?" in white/amber, cinematic thriller-adjacent mood but 
trustworthy, not scary. 9:16 vertical.
```

---

## 3. Ses / Jingle (Opsiyonel — Marka Sesi)

Uygulama içi bildirimler veya tanıtım videosu için kısa bir marka sesi
istersen:

### Araç: [ElevenLabs](https://elevenlabs.io) (ses) veya [Suno AI](https://suno.com) (müzik)

**Suno prompt:**
```
A short 5-second cinematic notification chime, calm but alert, minimal 
synth tones, conveys "safety" and "readiness" — not alarming or scary. 
Similar mood to a modern security app's confirmation sound. No lyrics, 
instrumental only.
```

---

## Öncelik Sıralaması (Bütçe/Zaman Kısıtlıysa)

1. **Play Store önizleme videosu** — en yüksek dönüşüm etkisi, öncelik 1
2. **Instagram Story** — organik trafik için ucuz ve hızlı, öncelik 2
3. Diğerleri — zaman/bütçe kalırsa
