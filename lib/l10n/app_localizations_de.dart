// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Sığınak';

  @override
  String get appTagline => 'Taktisches Krisentool';

  @override
  String get offline => 'Funktioniert offline · Internet nur für optionale Funktionen';

  @override
  String get emergencyNumbers => 'Notrufnummern';

  @override
  String get emergencyNumbersSubtitle =>
      'Notfallnummern — TR, EU, US und weltweit';

  @override
  String get firstAid => 'Erste Hilfe';

  @override
  String get firstAidSubtitle =>
      'Entscheidungsbaum — Bewusstlosigkeit, Blutung, Verbrennung...';

  @override
  String get disasterProtocols => 'Katastrophenschutz';

  @override
  String get disasterProtocolsSubtitle =>
      'Erdbeben · Überschwemmung · Brand · Konflikt · Chemisch · Kälte';

  @override
  String get survivalGuide => 'Überlebensratgeber';

  @override
  String get survivalGuideSubtitle =>
      'Wasser · Unterkunft · Feuer · Signalisierung — komplett offline';

  @override
  String get bugOutBag => 'Notfallrucksack';

  @override
  String get bugOutBagSubtitle =>
      'Notfallrucksack-Checkliste mit Ablaufdaten';

  @override
  String get psychSupport => 'Psychologische Unterstützung';

  @override
  String get psychSupportSubtitle =>
      'Box-Atmung 4-4-4-4 — Panik-Kontroll-Animation';

  @override
  String get journal => 'Verschlüsseltes Tagebuch';

  @override
  String get journalSubtitle =>
      'AES-256-verschlüsselte Notizen — PIN-geschützt';

  @override
  String get tacticalTools => 'Taktische Werkzeuge';

  @override
  String get tacticalToolsSubtitle =>
      'Morse-SOS · Rotlicht-Modus · Stauband-Timer';

  @override
  String get sensors => 'Sensoren & Kompass';

  @override
  String get sensorsSubtitle =>
      'Kompass · Barometer · Beschleunigungssensor · Sturzerkennung';

  @override
  String get bleMessaging => 'Mesh-Messaging';

  @override
  String get bleMessagingSubtitle =>
      'BLE-Offline-Messaging — kein Internet erforderlich';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsSubtitle => 'Sprache · Theme · Akkumodus';

  @override
  String get language => 'Sprache';

  @override
  String get theme => 'Design';

  @override
  String get darkTheme => 'Dunkel (Standard)';

  @override
  String get redLightTheme => 'Rotlicht-Modus';

  @override
  String get batterySaving => 'Akkusparmodus';

  @override
  String get batterySavingDesc =>
      'Reduziert Sensorabfragen und Bildschirmhelligkeit';

  @override
  String get selectLanguage => 'Sprache wählen';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get german => 'Deutsch';

  @override
  String get new_ => 'NEU';

  @override
  String get sos => 'SOS';

  @override
  String get back => 'Zurück';

  @override
  String get done => 'Fertig';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get unlock => 'Entsperren';

  @override
  String get createPin => 'PIN erstellen';

  @override
  String get enterPin => 'PIN eingeben';

  @override
  String get confirmPin => 'PIN bestätigen';

  @override
  String get pinMismatch => 'PINs stimmen nicht überein';

  @override
  String get pinTooShort => 'PIN muss mindestens 4 Stellen haben';

  @override
  String get incorrectPin => 'Falscher PIN. Erneut versuchen.';

  @override
  String get journalProtect => 'Tagebuch schützen';

  @override
  String get journalProtectDesc =>
      'Erstellen Sie eine PIN, um Ihre Einträge mit AES-256 zu verschlüsseln.';

  @override
  String get journalLocked => 'PIN eingeben';

  @override
  String get journalLockedDesc =>
      'Ihr Tagebuch ist verschlüsselt. PIN eingeben zum Entsperren.';

  @override
  String get newEntry => 'Neuer Eintrag';

  @override
  String get noEntries => 'Noch keine Einträge';

  @override
  String get noEntriesDesc =>
      'Tippen Sie unten, um Ihren ersten verschlüsselten Eintrag zu schreiben.';

  @override
  String get writeHere => 'Schreiben Sie hier Ihre Gedanken...';

  @override
  String get deleteEntry => 'Eintrag löschen?';

  @override
  String get deleteEntryDesc =>
      'Dieser Eintrag wird dauerhaft gelöscht und kann nicht wiederhergestellt werden.';

  @override
  String get copyNumber => 'in Zwischenablage kopiert';

  @override
  String get tapToCopy => 'TIPPEN SIE EINE NUMMER ZUM KOPIEREN';

  @override
  String get sosCannotCall =>
      'Können Sie nicht anrufen? Versuchen Sie SMS oder WhatsApp.\nMerken Sie sich immer Ihre lokale Notrufnummer.';

  @override
  String get breatheIn => 'Einatmen';

  @override
  String get hold => 'Halten';

  @override
  String get breatheOut => 'Ausatmen';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stopp';

  @override
  String get boxBreathing => 'Box-Atmung  4-4-4-4';

  @override
  String get boxBreathingDesc =>
      'Von Militär und Ersthelfern zur Stressreduzierung eingesetzt';

  @override
  String get tourniquetTimer => 'Stauband-Timer';

  @override
  String get tourniquetAlert => 'STAUBAND-ALARM';

  @override
  String get tourniquetAlertDesc =>
      '15 Minuten sind vergangen.\n\nLockern Sie das Stauband für 1–2 Minuten, dann wieder festziehen wenn Blutung anhält.\n\nSuchen Sie sofort medizinische Notfallversorgung.';

  @override
  String get start15min => '15-Minuten-Alarm starten';

  @override
  String get cancelTimer => 'Timer abbrechen';

  @override
  String get restart15min => 'Neustart';

  @override
  String get morseSOS => 'Morse-SOS';

  @override
  String get morseSOSDesc =>
      'Blinkt das Gerät-Licht im SOS-Muster ··· — — — ··· kontinuierlich.';

  @override
  String get startSOS => 'SOS-Signal starten';

  @override
  String get stopSOS => 'SOS-Signal stoppen';

  @override
  String get transmitting => 'SENDET';

  @override
  String get redLightMode => 'Rotlicht-Modus';

  @override
  String get redLightModeDesc =>
      'Nachtsicht — wechselt die gesamte Benutzeroberfläche zu reinem Rot/Schwarz.';

  @override
  String get compass => 'Kompass';

  @override
  String get altitude => 'Höhe';

  @override
  String get pressure => 'Luftdruck';

  @override
  String get acceleration => 'Beschleunigung';

  @override
  String get fallDetected => 'STURZ ERKANNT';

  @override
  String get bleScanning => 'Suche nach Geräten in der Nähe...';

  @override
  String get bleSend => 'Nachricht senden';

  @override
  String get bleNoDevices => 'Keine Geräte in der Nähe gefunden';

  @override
  String get bleMessage => 'Notfallnachricht';

  @override
  String get readiness => 'Notfallrucksack-Bereitschaft';

  @override
  String get itemsRemaining => 'Artikel fehlen — zum Abhaken tippen.';

  @override
  String get bagReady => 'Ihre Tasche ist vollständig bereit!';

  @override
  String get resetChecklist => 'Checkliste zurücksetzen?';

  @override
  String get resetDesc => 'Alle Häkchen werden gelöscht.';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get selectEmergency => 'Notfalltyp auswählen:';

  @override
  String get stepOf => 'Schritt';

  @override
  String get ofWord => 'von';

  @override
  String get complete => 'Abgeschlossen';

  @override
  String get whatHappens => 'Was passiert?';

  @override
  String get danger => 'GEFAHR — Bereich ist NICHT sicher.';

  @override
  String get dangerDesc =>
      '• NÄHERN Sie sich dem Opfer NICHT.\n• Stellen Sie zuerst IHRE Sicherheit sicher.\n• Bewegen Sie sich in einen sicheren Bereich.\n• Rufen Sie die Notfalldienste an.';

  @override
  String get returnToCategories => 'Zurück zu Kategorien';

  @override
  String get searchGuide => 'Ratgeber durchsuchen...';

  @override
  String get noResults => 'Keine Ergebnisse für';

  @override
  String get procedureComplete => 'Verfahren abgeschlossen.';

  @override
  String get permissionRequired =>
      'Kamera-Berechtigung für Taschenlampe erforderlich.\nBitte in Einstellungen erlauben.';

  @override
  String get approaching15 =>
      '⚠ Nähert sich 15 Min — zum Lockern bereit machen';

  @override
  String get tourniquetWarning =>
      'Alle 15 Min lockern um dauerhaften Gewebeschaden zu verhindern.';

  @override
  String get dismiss => 'Schließen';

  @override
  String get morseReference => 'Morse-Code Referenz';

  @override
  String get phases => 'Phasen';

  @override
  String get steps => 'Schritte';

  @override
  String get version => 'v6.0';

  @override
  String get repairGuide => 'Reparatur-Ratgeber';
  @override
  String get repairGuideSubtitle => 'Fahrzeug · Elektrik · Grundreparaturen — offline';
  @override
  String get repairGuideInfo => 'Grundlegende Reparaturanleitungen bei Fahrzeugpannen oder Stromausfall.';
  @override
  String get repairCategoryVehicle => 'Fahrzeugprobleme';
  @override
  String get repairCategoryElectric => 'Elektrik & Elektronik';
  @override
  String get repairCategoryBasic => 'Grundreparaturen';

  @override
  String get healthMonitor => 'Vitalwerte-Ratgeber';
  @override
  String get healthMonitorSubtitle => 'Puls · Schock · Unterkühlung · Krisenprotokolle';
  @override
  String get healthMonitorInfo => 'Gesundheitsbewertung und Reaktionsleitfaden für Krisensituationen.';
  @override
  String get healthCategoryVitals => 'Vitalzeichen';
  @override
  String get healthCategoryShock => 'Schock & Notfall';
  @override
  String get healthCategoryEnviron => 'Umweltbedingte Gefahren';
}
