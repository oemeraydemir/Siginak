// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Sığınak';

  @override
  String get appTagline => 'Taktik Kriz Aracı';

  @override
  String get offline => 'Çevrimdışı çalışır · internet yalnızca isteğe bağlı özellikler için';

  @override
  String get emergencyNumbers => 'Acil Numaralar';

  @override
  String get emergencyNumbersSubtitle =>
      'Acil hatlar — TR, EU, US ve dünya geneli numaralar';

  @override
  String get firstAid => 'İlk Yardım';

  @override
  String get firstAidSubtitle =>
      'Karar ağacı — bilinçsizlik, kanama, yanık, boğulma...';

  @override
  String get disasterProtocols => 'Afet Protokolleri';

  @override
  String get disasterProtocolsSubtitle =>
      'Deprem · Sel · Yangın · Çatışma · Kimyasal · Soğuk';

  @override
  String get survivalGuide => 'Hayatta Kalma Rehberi';

  @override
  String get survivalGuideSubtitle =>
      'Su · Barınak · Ateş · Sinyal — tam offline kütüphane';

  @override
  String get bugOutBag => 'Acil Çanta';

  @override
  String get bugOutBagSubtitle =>
      'Acil çanta listesi — son kullanma tarihi takibi';

  @override
  String get psychSupport => 'Psikolojik Destek';

  @override
  String get psychSupportSubtitle =>
      'Box breathing 4-4-4-4 — panik kontrolü animasyonu';

  @override
  String get journal => 'Şifreli Günlük';

  @override
  String get journalSubtitle => 'AES-256 şifreli kişisel notlar — PIN korumalı';

  @override
  String get tacticalTools => 'Taktik Araçlar';

  @override
  String get tacticalToolsSubtitle =>
      'Morse SOS · Kırmızı ışık modu · Turnike zamanlayıcısı';

  @override
  String get sensors => 'Sensörler ve Pusula';

  @override
  String get sensorsSubtitle =>
      'Pusula · Barometre · İvmeölçer · Düşme tespiti';

  @override
  String get bleMessaging => 'Mesh Mesajlaşma';

  @override
  String get bleMessagingSubtitle =>
      'BLE offline mesajlaşma — internet gerekmez';

  @override
  String get settings => 'Ayarlar';

  @override
  String get settingsSubtitle => 'Dil · Tema · Pil modu';

  @override
  String get language => 'Dil';

  @override
  String get theme => 'Tema';

  @override
  String get darkTheme => 'Koyu (Varsayılan)';

  @override
  String get redLightTheme => 'Kırmızı Işık Modu';

  @override
  String get batterySaving => 'Pil Tasarruf Modu';

  @override
  String get batterySavingDesc =>
      'Sensör yoklamasını ve ekran parlaklığını azaltır';

  @override
  String get selectLanguage => 'Dil Seç';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get german => 'Deutsch';

  @override
  String get new_ => 'YENİ';

  @override
  String get sos => 'SOS';

  @override
  String get back => 'Geri';

  @override
  String get done => 'Tamam';

  @override
  String get cancel => 'İptal';

  @override
  String get confirm => 'Onayla';

  @override
  String get delete => 'Sil';

  @override
  String get save => 'Kaydet';

  @override
  String get unlock => 'Kilidi Aç';

  @override
  String get createPin => 'PIN Oluştur';

  @override
  String get enterPin => 'PIN Gir';

  @override
  String get confirmPin => 'PIN Onayla';

  @override
  String get pinMismatch => 'PIN\'ler eşleşmiyor';

  @override
  String get pinTooShort => 'PIN en az 4 haneli olmalı';

  @override
  String get incorrectPin => 'Yanlış PIN. Tekrar deneyin.';

  @override
  String get journalProtect => 'Günlüğünüzü Koruyun';

  @override
  String get journalProtectDesc =>
      'Girişlerinizi AES-256 ile şifrelemek için PIN oluşturun.';

  @override
  String get journalLocked => 'PIN\'inizi Girin';

  @override
  String get journalLockedDesc =>
      'Günlüğünüz şifreli. Kilidi açmak için PIN\'inizi girin.';

  @override
  String get newEntry => 'Yeni Giriş';

  @override
  String get noEntries => 'Henüz giriş yok';

  @override
  String get noEntriesDesc =>
      'İlk şifreli girişinizi yazmak için aşağıdaki butona basın.';

  @override
  String get writeHere => 'Düşüncelerinizi buraya yazın...';

  @override
  String get deleteEntry => 'Giriş Silinsin mi?';

  @override
  String get deleteEntryDesc =>
      'Bu giriş kalıcı olarak silinir ve geri alınamaz.';

  @override
  String get copyNumber => 'panoya kopyalandı';

  @override
  String get tapToCopy => 'KOPYALAMAK İÇİN NUMARAYA DOKUNUN';

  @override
  String get sosCannotCall =>
      'Arama yapamıyor musunuz? SMS veya WhatsApp deneyin.\nYerel acil numaranızı her zaman ezberleyin.';

  @override
  String get breatheIn => 'Nefes Al';

  @override
  String get hold => 'Tut';

  @override
  String get breatheOut => 'Nefes Ver';

  @override
  String get start => 'Başlat';

  @override
  String get stop => 'Durdur';

  @override
  String get boxBreathing => 'Box Breathing  4-4-4-4';

  @override
  String get boxBreathingDesc =>
      'Askeri ve acil servis personeli tarafından akut stresi azaltmak için kullanılır';

  @override
  String get tourniquetTimer => 'Turnike Zamanlayıcısı';

  @override
  String get tourniquetAlert => 'TURNİKE ALARMI';

  @override
  String get tourniquetAlertDesc =>
      '15 dakika geçti.\n\nKanın tekrar dolaşması için turnikeyi 1–2 dakika gevşetin, kanama devam ederse tekrar sıkın.\n\nDerhal acil tıbbi yardım isteyin.';

  @override
  String get start15min => '15 Dakika Alarmını Başlat';

  @override
  String get cancelTimer => 'Zamanlayıcıyı İptal Et';

  @override
  String get restart15min => 'Yeniden Başlat';

  @override
  String get morseSOS => 'Morse SOS';

  @override
  String get morseSOSDesc =>
      'Fener ışığını sürekli SOS deseninde ··· — — — ··· yakar.';

  @override
  String get startSOS => 'SOS Sinyali Başlat';

  @override
  String get stopSOS => 'SOS Sinyali Durdur';

  @override
  String get transmitting => 'İLETİYOR';

  @override
  String get redLightMode => 'Kırmızı Işık Modu';

  @override
  String get redLightModeDesc =>
      'Gece görüşü — tüm arayüzü saf kırmızı/siyaha geçirir.';

  @override
  String get compass => 'Pusula';

  @override
  String get altitude => 'Yükseklik';

  @override
  String get pressure => 'Basınç';

  @override
  String get acceleration => 'İvme';

  @override
  String get fallDetected => 'DÜŞME TESPİT EDİLDİ';

  @override
  String get bleScanning => 'Yakındaki cihazlar taranıyor...';

  @override
  String get bleSend => 'Mesaj Gönder';

  @override
  String get bleNoDevices => 'Yakında cihaz bulunamadı';

  @override
  String get bleMessage => 'Acil Mesaj';

  @override
  String get readiness => 'Acil Çanta Hazırlığı';

  @override
  String get itemsRemaining => 'öğe eksik — işaretlemek için dokunun.';

  @override
  String get bagReady => 'Çantanız tamamen hazır!';

  @override
  String get resetChecklist => 'Liste Sıfırlansın mı?';

  @override
  String get resetDesc => 'Tüm işaretler temizlenecek.';

  @override
  String get reset => 'Sıfırla';

  @override
  String get selectEmergency => 'Acil durum türünü seçin:';

  @override
  String get stepOf => 'Adım';

  @override
  String get ofWord => '/';

  @override
  String get complete => 'Tamamlandı';

  @override
  String get whatHappens => 'Ne oluyor?';

  @override
  String get danger => 'TEHLİKE — Bölge GÜVENLİ DEĞİL.';

  @override
  String get dangerDesc =>
      '• Mağdura YAKLAŞMAYIN.\n• Önce KENDİ güvenliğinizi sağlayın.\n• Güvenli bir alana geçin.\n• Acil servisleri arayın.';

  @override
  String get returnToCategories => 'Kategorilere Dön';

  @override
  String get searchGuide => 'Rehberde ara...';

  @override
  String get noResults => 'Sonuç bulunamadı:';

  @override
  String get procedureComplete => 'Prosedür tamamlandı.';

  @override
  String get permissionRequired =>
      'Fener için kamera izni gerekli.\nLütfen Ayarlar\'dan izin verin.';

  @override
  String get approaching15 =>
      '⚠ 15 dakikaya yaklaşıyor — gevşetmeye hazırlanın';

  @override
  String get tourniquetWarning =>
      'Doku hasarını önlemek için her 15 dakikada bir gevşetin.';

  @override
  String get dismiss => 'Kapat';

  @override
  String get morseReference => 'Morse Kodu Referansı';

  @override
  String get phases => 'faz';

  @override
  String get steps => 'adım';

  @override
  String get version => 'v6.0';

  // ── Repair Guide ──────────────────────────────────────────────────────────
  @override
  String get repairGuide => 'Tamir Rehberi';
  @override
  String get repairGuideSubtitle => 'Araç · Elektrik · Temel tamir — offline';
  @override
  String get repairGuideInfo => 'Araç arızası veya elektrik kesintisinde temel tamir kılavuzları.';
  @override
  String get repairCategoryVehicle => 'Araç Arızaları';
  @override
  String get repairCategoryElectric => 'Elektrik & Elektronik';
  @override
  String get repairCategoryBasic => 'Temel Tamir';

  // ── Health Monitor ────────────────────────────────────────────────────────
  @override
  String get healthMonitor => 'Hayati Belirti Rehberi';
  @override
  String get healthMonitorSubtitle => 'Nabız · Şok belirtileri · Hipotermiye karşı kriz protokolleri';
  @override
  String get healthMonitorInfo => 'Kriz ortamında sağlık durumu değerlendirme ve müdahale rehberi.';
  @override
  String get healthCategoryVitals => 'Hayati Belirtiler';
  @override
  String get healthCategoryShock => 'Şok & Acil';
  @override
  String get healthCategoryEnviron => 'Çevre Kaynaklı';
}
