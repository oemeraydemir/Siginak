# Sığınak → Global: Yol Haritası

Bu doküman, Sığınak'ı global pazara çıkaracak, rakiplerin önüne geçirecek kapsamlı bir yol haritasıdır. Kodda **şu an yaptığım iki kritik düzeltme** en altta ayrıca açıklanıyor.

## 🔴 Tespit Edilen Kritik Sorun (Faz 0 — En Öncelikli)

Proje TR/EN/DE için `flutter_localizations` altyapısını ve `.arb` dosyalarını içeriyor, **ama hiçbir ekran bunu kullanmıyor.** Taradığım tüm `lib/features/**/screens/*.dart` dosyalarında `AppLocalizations` hiç çağrılmıyor — her yerde sabit (hardcoded) İngilizce/Türkçe metin var. Yani kullanıcı dili değiştirse de ekran metinleri değişmiyor.

Ayrıca veri dosyaları (`assets/data/*.json`) birbirinden tutarsız:
| Dosya | Durum |
|---|---|
| `survival_guide.json` | ✅ Doğru yapı: her alan `_tr/_en/_de` son ekiyle 3 dilde |
| `emergency_contacts.json` | ❌ Sadece Türkçe içerik (düzelttim ↓) |
| `first_aid.json` | ❌ Sadece İngilizce içerik |
| `disaster_protocols.json` | ❌ Sadece Türkçe içerik |
| `radio_frequencies.json` | ⚠️ Çoğunlukla teknik/sayısal, kısmen İngilizce açıklama |

**Bu turda yaptığım düzeltme:** `emergency_contacts.json`'u `survival_guide.json`'daki doğru `_tr/_en/_de` desenine taşıdım, `EmergencyContact`/`EmergencyRegion` modellerini ve repository'yi locale parametresi alacak şekilde güncelledim, ve `EmergencyContactsScreen`'i hem gerçek `AppLocalizations` kullanacak hem de aktif dile göre veri yükleyecek şekilde düzelttim. Bu, projedeki **doğru desenin nasıl her yere uygulanması gerektiğinin canlı örneği.**

### Faz 0 — Geri kalanını tamamlamak için yapılacaklar
1. `first_aid.json` ve `disaster_protocols.json`'u aynı `_tr/_en/_de` desenine çevir (içerik tıbbi/kritik olduğu için çeviriler bir uzman tarafından gözden geçirilmeli).
2. Geri kalan tüm ekranlarda (`home`, `first_aid`, `disaster`, `survival_guide`, `radio`, `bug_out_bag`, `psych_support`, `journal`, `tactical_tools`) sabit metinleri `AppLocalizations.of(context)!.xxx` çağrılarıyla değiştir.
3. `app_en.arb` / `app_tr.arb` / `app_de.arb`'da eksik olan tüm UI string'lerini ekle (şu an yaklaşık 120 key var; gerçek ekranlardaki tüm metinler sayıldığında muhtemelen 300-400 key gerekecek).

## 🌍 Faz 1 — Çok Dillilik Genişletmesi

Şu an: TR, EN, DE. Önerilen hedef dil seti (afet/kriz uygulamaları için coğrafi öncelik):
- **Arapça (ar)** — RTL desteği gerekir, Orta Doğu/Kuzey Afrika acil durum kullanıcı tabanı çok büyük
- **İspanyolca (es)** — Latin Amerika + ABD
- **Fransızca (fr)** — Afrika, Avrupa
- **Rusça (ru)** — Doğu Avrupa
- **Ukraynaca (uk)** — aktif kriz bölgesi, gerçek kullanım ihtiyacı yüksek
- **Farsça (fa)** — RTL, deprem bölgesi
- **Urduca/Hintçe (ur/hi)** — yüksek nüfus, deprem/sel bölgesi
- **Endonezce (id)** — deprem/tsunami bölgesi

Teknik gereksinimler:
- `LocaleProvider.supportedLocales` listesini genişlet.
- Arapça/Farsça için `Directionality` / RTL düzen testleri (ikon yönleri, "geri" okları, vs.).
- Cihaz dili otomatik algılama: `MaterialApp`'te `localeResolutionCallback` ekleyerek kullanıcının telefon dilini ilk açılışta otomatik seçme (şu an varsayılan sabit `tr`).
- Çeviri kalitesi: özellikle ilk yardım/afet talimatları için **profesyonel/uzman çevirisi** şart — yanlış çeviri hayati risk taşır. Makine çevirisi sadece taslak olarak kullanılmalı.

## 🚀 Faz 2 — Rakiplerin Önüne Geçecek Özellikler

Bu kategoride uygulamanın "offline-first" felsefesini koruyarak eklenebilecek, rakiplerde sık görülmeyen özellikler:

1. **Çevrimdışı harita + en yakın sığınak/toplanma alanı** — önceden indirilmiş vektör harita + GPS, internet olmadan çalışır.
2. **Aile/grup "Ben güvendeyim" sinyali** — Bluetooth mesh (zaten `flutter_blue_plus` bağımlılığı var) ile internet olmadan yakındaki cihazlara durum yayını.
3. **Offline çeviri/işaret kartları** — afet bölgesinde farklı dil konuşan kurtarma ekipleriyle iletişim için resimli/ikonlu "yardım istiyorum / yaralıyım / su gerekiyor" kartları, tüm dillerde.
4. **Sesli (TTS) talimat okuma** — eller meşgulken veya görme güçlüğü olan kullanıcılar için ilk yardım adımlarının sesli okunması (cihaz üstü TTS, internet gerekmez).
5. **Düzenli "deprem çantası" son kullanma tarihi hatırlatıcıları** — su, ilaç, pil son kullanma tarihi takibi (yerel bildirim, internet gerekmez).
6. **Bölgeye özel afet protokolleri** — GPS/IP olmadan, kullanıcının seçtiği ülkeye göre (deprem/kasırga/sel/yangın) öncelik sıralaması farklılaştırma.
7. **Erişilebilirlik** — büyük dokunma alanları, yüksek kontrast modu, ekran okuyucu (`Semantics`) etiketleri eksiksiz olmalı; kriz anında motor/görsel kısıtlılığı olan kullanıcılar için kritik.
8. **Widget / kilit ekranı kısayolu** — tek dokunuşla "Acil Numaralar" veya el feneri/SOS ışık sinyali.

## 🛠️ Faz 3 — Mimari ve Kod Kalitesi

1. **State management tutarlılığı** — `provider` kullanılıyor, bu iyi; ama veri yükleme her ekranda `FutureBuilder`/`initState` karışık şekilde tekrar yazılıyor. Ortak bir `AsyncDataProvider<T>` ya da `riverpod`'a geçiş tekrarı azaltır.
2. **Test kapsamı** — şu an görünür bir `test/` klasörü yok; en azından ilk yardım karar ağacı (`first_aid` decision tree) gibi hayati mantığın birim testleri olmalı.
3. **Hata yönetimi** — JSON yükleme/parse hataları (`rootBundle.loadString` başarısız olursa) hiçbir yerde yakalanmıyor; uygulama beyaz ekran/crash verebilir. Try/catch + kullanıcıya "içerik yüklenemedi" mesajı eklenmeli.
4. **CI/CD** — dil dosyaları büyüdükçe eksik çeviri anahtarlarını otomatik tespit eden bir script (`flutter gen-l10n` + eksik key kontrolü) CI'a eklenmeli.
5. **Sürüm/feature flag** — yeni dilleri/özellikleri kademeli açmak için basit bir local feature-flag sistemi.

## 📦 Faz 4 — Yayın Öncesi (App Store / Play Store)

1. Mağaza listeleme metinleri ve ekran görüntüleri her desteklenen dilde hazırlanmalı (ASO — App Store Optimization, rakiplerin önüne geçmek için kritik).
2. Gizlilik politikası — uygulama "zero network permissions / offline-first" diyor; bunu mağaza listesinde ve içeride açıkça vurgulamak büyük bir güven/farklılaşma noktası (çoğu rakip internet/takip istiyor).
3. Erişilebilirlik mağaza etiketleri (Play Store Accessibility uyumluluğu).

---

## Bu Turda Yapılan Değişiklikler (özet)

- `assets/data/emergency_contacts.json`: TR-only yapıdan `_tr/_en/_de` çok dilli yapıya çevrildi.
- `lib/features/emergency_contacts/models/emergency_contact.dart`: locale parametresine göre doğru dili seçen, eksikse İngilizce'ye düşen (`fallback`) mantık eklendi.
- `lib/features/emergency_contacts/data/emergency_contacts_repository.dart`: `loadRegions(languageCode)` artık dil parametresi alıyor.
- `lib/features/emergency_contacts/screens/emergency_contacts_screen.dart`: gerçek `AppLocalizations` kullanılıyor, dil değişiminde veriler otomatik yeniden yükleniyor.

**Sıradaki en yüksek öncelik:** Faz 0'ın 1. ve 2. maddeleri — `first_aid.json` ve `disaster_protocols.json`'u aynı desene çevirmek ve diğer ekranları `AppLocalizations`'a bağlamak. Bu olmadan "multilanguage" iddiası sadece görünüşte kalır.
