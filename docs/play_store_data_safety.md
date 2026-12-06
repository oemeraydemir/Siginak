# Play Console — "Veri Güvenliği" (Data Safety) Formu Doldurma Rehberi

Play Console'da uygulamayı yayınlarken bu form **zorunludur**. Sığınak'ın
gerçek veri kullanımına göre doldurman gereken alanlar aşağıda.

Play Console → App content → Data safety → Start

---

## 1. Veri Toplama

**Soru: "Does your app collect or share any of the required user data types?"**
→ **Evet** (billing/purchase bilgisi Google tarafından işlenir)

## 2. Veri Tipleri

### Financial info
- ☑️ **Purchase history** — toplanır (Google Play Billing üzerinden)
  - Amaç: **App functionality** (satın alınan ürünü aktive etmek için)
  - Paylaşılıyor mu? **Hayır** (üçüncü taraflarla paylaşılmıyor — sadece Google Play işliyor)
  - Şifreli mi aktarılıyor? **Evet**
  - Kullanıcı silebilir mi? **Evet** (Google Play hesap ayarlarından)

### Location (Approximate / Precise)
Uygulama konumu yalnızca kullanıcı "Konumumu ekle" anahtarını açarsa, cihaz üzerinde
okur ve mesaj metnine ekler. Konum **saklanmaz** ve geliştiricinin sunucusuna
**gönderilmez**; metni SMS/paylaşım ile kullanıcı kendisi iletir.
→ Önerilen işaretleme: **Toplanmıyor / Paylaşılmıyor** (yalnızca cihaz üzerinde işleniyor
ve kullanıcının kendi eylemiyle iletiliyor). Play Console'daki soru metni sürüme göre
değişebilir; formu doldururken tanımı tekrar okuyun, emin değilseniz en
ihtiyatlı seçeneği (konumu "kullanıcı tarafından başlatılan paylaşım" olarak açıklamak) tercih edin.

### Diğer tüm kategoriler (Personal info, Messages, Photos, Contacts, vb.)
→ **Toplanmıyor** olarak işaretle

**Neden:** Sığınak'ın topladığı TEK veri, Google Play Billing'in kendisinin
işlediği satın alma bilgisidir. Aile üyeleri, günlük girişleri, ayarlar —
hepsi cihazda yerel olarak saklanır, hiçbir sunucuya gönderilmez.

---

## 3. Güvenlik Uygulamaları

- ☑️ **Data is encrypted in transit** → Evet (HTTPS zorunlu, network_security_config ile garanti altına alındı)
- ☑️ **Users can request data deletion** → Evet, şu şekilde açıkla:
  > "Uygulamayı cihazdan kaldırmak tüm yerel verileri siler. Hiçbir veri sunucuda saklanmadığı için ek bir silme talebi gerekmez."

---

## 4. Reklamlar

**Soru: "Does your app contain ads?"**
→ **Hayır** (Sığınak'ta reklam yok — sadece IAP ile gelir modeli)

---

## 5. İçerik Derecelendirmesi (Content Rating)

Play Console → App content → Content rating anketini doldururken:

- Şiddet: **Yok / Minimal** (ilk yardım/tıbbi içerik eğitim amaçlı, grafik değil)
- Kullanıcı üretimi içerik: **Hayır** (günlük girişleri paylaşılmıyor, sadece kişisel)
- Sonuç genelde: **PEGI 3 / Everyone**

---

## 6. Hedef Kitle (Target Audience)

- ☑️ **13 yaş ve üzeri** işaretle (çocuklara yönelik değil, tıbbi/kriz içeriği var)
- "Families" politikasına dahil ETME (13 yaş altına yönelik olmadığı için gerekmiyor)

---

## 7. Gizlilik Politikası URL'si

Play Console → App content → Privacy Policy alanına:
```
https://siginak.app/privacy
```
(`docs/privacy_policy.html` dosyasını bu adrese yayınlaman gerekiyor — GitHub Pages ücretsiz ve yeterli)

---

## Özet Checklist

- [ ] Data safety formu dolduruldu (yukarıdaki gibi)
- [ ] Content rating anketi tamamlandı
- [ ] Privacy Policy URL'si canlıda ve erişilebilir
- [ ] Target audience 13+ olarak işaretlendi
- [ ] Ads: Hayır olarak işaretlendi
