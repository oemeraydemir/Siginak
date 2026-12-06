// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sığınak';

  @override
  String get appTagline => 'Tactical Crisis Tool';

  @override
  String get offline => 'Works offline · internet only for optional features';

  @override
  String get emergencyNumbers => 'Emergency Numbers';

  @override
  String get emergencyNumbersSubtitle =>
      'Emergency lines — TR, EU, US and global numbers';

  @override
  String get firstAid => 'First Aid';

  @override
  String get firstAidSubtitle =>
      'Decision tree — unconscious, bleeding, burns, choking...';

  @override
  String get disasterProtocols => 'Disaster Protocols';

  @override
  String get disasterProtocolsSubtitle =>
      'Earthquake · Flood · Fire · Conflict · Chemical · Cold';

  @override
  String get survivalGuide => 'Survival Guide';

  @override
  String get survivalGuideSubtitle =>
      'Water · Shelter · Fire · Signaling — fully offline library';

  @override
  String get bugOutBag => 'Emergency Bag';

  @override
  String get bugOutBagSubtitle =>
      'Emergency bag checklist with expiry dates';

  @override
  String get psychSupport => 'Psychological Support';

  @override
  String get psychSupportSubtitle =>
      'Box breathing 4-4-4-4 — panic control animation';

  @override
  String get journal => 'Private Journal';

  @override
  String get journalSubtitle =>
      'AES-256 encrypted personal notes — PIN protected';

  @override
  String get tacticalTools => 'Tactical Tools';

  @override
  String get tacticalToolsSubtitle =>
      'Morse SOS · Red-light mode · Tourniquet timer';

  @override
  String get sensors => 'Sensors & Compass';

  @override
  String get sensorsSubtitle =>
      'Compass · Barometer · Accelerometer · Fall detection';

  @override
  String get bleMessaging => 'Mesh Messaging';

  @override
  String get bleMessagingSubtitle =>
      'BLE offline messaging — no internet needed';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSubtitle => 'Language · Theme · Battery mode';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get darkTheme => 'Dark (Default)';

  @override
  String get redLightTheme => 'Red-Light Mode';

  @override
  String get batterySaving => 'Battery Saving Mode';

  @override
  String get batterySavingDesc =>
      'Reduces sensor polling and screen brightness';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get german => 'Deutsch';

  @override
  String get new_ => 'NEW';

  @override
  String get sos => 'SOS';

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get unlock => 'Unlock';

  @override
  String get createPin => 'Create PIN';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get confirmPin => 'Confirm PIN';

  @override
  String get pinMismatch => 'PINs do not match';

  @override
  String get pinTooShort => 'PIN must be at least 4 digits';

  @override
  String get incorrectPin => 'Incorrect PIN. Try again.';

  @override
  String get journalProtect => 'Protect Your Journal';

  @override
  String get journalProtectDesc =>
      'Create a PIN to encrypt your entries with AES-256.';

  @override
  String get journalLocked => 'Enter Your PIN';

  @override
  String get journalLockedDesc =>
      'Your journal is encrypted. Enter your PIN to unlock.';

  @override
  String get newEntry => 'New Entry';

  @override
  String get noEntries => 'No entries yet';

  @override
  String get noEntriesDesc =>
      'Tap the button below to write your first encrypted entry.';

  @override
  String get writeHere => 'Write your thoughts here...';

  @override
  String get deleteEntry => 'Delete Entry?';

  @override
  String get deleteEntryDesc =>
      'This entry is permanently deleted and cannot be recovered.';

  @override
  String get copyNumber => 'copied to clipboard';

  @override
  String get tapToCopy => 'TAP ANY NUMBER TO COPY';

  @override
  String get sosCannotCall =>
      'Can\'t call? Try SMS or WhatsApp.\nAlways memorize your local emergency number.';

  @override
  String get breatheIn => 'Breathe In';

  @override
  String get hold => 'Hold';

  @override
  String get breatheOut => 'Breathe Out';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get boxBreathing => 'Box Breathing  4-4-4-4';

  @override
  String get boxBreathingDesc =>
      'Used by military and emergency responders to reduce acute stress';

  @override
  String get tourniquetTimer => 'Tourniquet Timer';

  @override
  String get tourniquetAlert => 'TOURNIQUET ALERT';

  @override
  String get tourniquetAlertDesc =>
      '15 minutes have elapsed.\n\nLoosen the tourniquet for 1–2 minutes to restore circulation, then re-tighten if bleeding continues.\n\nSeek emergency medical care immediately.';

  @override
  String get start15min => 'Start 15-Minute Alert';

  @override
  String get cancelTimer => 'Cancel Timer';

  @override
  String get restart15min => 'Restart';

  @override
  String get morseSOS => 'Morse SOS';

  @override
  String get morseSOSDesc =>
      'Flashes torch in SOS pattern ··· — — — ··· continuously.';

  @override
  String get startSOS => 'Start SOS Signal';

  @override
  String get stopSOS => 'Stop SOS Signal';

  @override
  String get transmitting => 'TRANSMITTING';

  @override
  String get redLightMode => 'Red-Light Mode';

  @override
  String get redLightModeDesc =>
      'Night vision — switches entire UI to pure red / black.';

  @override
  String get compass => 'Compass';

  @override
  String get altitude => 'Altitude';

  @override
  String get pressure => 'Pressure';

  @override
  String get acceleration => 'Acceleration';

  @override
  String get fallDetected => 'FALL DETECTED';

  @override
  String get bleScanning => 'Scanning for nearby devices...';

  @override
  String get bleSend => 'Send Message';

  @override
  String get bleNoDevices => 'No nearby devices found';

  @override
  String get bleMessage => 'Emergency Message';

  @override
  String get readiness => 'Emergency Bag Readiness';

  @override
  String get itemsRemaining => 'items remaining — tap to check off.';

  @override
  String get bagReady => 'Your bag is fully ready!';

  @override
  String get resetChecklist => 'Reset Checklist?';

  @override
  String get resetDesc => 'All checkmarks will be cleared.';

  @override
  String get reset => 'Reset';

  @override
  String get selectEmergency => 'Select emergency type:';

  @override
  String get stepOf => 'Step';

  @override
  String get ofWord => 'of';

  @override
  String get complete => 'Complete';

  @override
  String get whatHappens => 'What happens?';

  @override
  String get danger => 'DANGER — Area is NOT safe.';

  @override
  String get dangerDesc =>
      '• Do NOT approach the victim.\n• Ensure YOUR safety first.\n• Move to a safe location.\n• Call emergency services.';

  @override
  String get returnToCategories => 'Return to Categories';

  @override
  String get searchGuide => 'Search guide...';

  @override
  String get noResults => 'No results for';

  @override
  String get procedureComplete => 'Procedure complete.';

  @override
  String get permissionRequired =>
      'Camera permission required for flashlight.\nPlease grant it in Settings.';

  @override
  String get approaching15 => '⚠ Approaching 15 min — prepare to loosen';

  @override
  String get tourniquetWarning =>
      'Loosen every 15 min to prevent permanent tissue damage.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get morseReference => 'Morse Code Reference';

  @override
  String get phases => 'phases';

  @override
  String get steps => 'steps';

  @override
  String get version => 'v6.0';

  @override
  String get repairGuide => 'Repair Guide';
  @override
  String get repairGuideSubtitle => 'Vehicle · Electrical · Basic repairs — offline';
  @override
  String get repairGuideInfo => 'Basic repair guides for vehicle breakdowns or power failures.';
  @override
  String get repairCategoryVehicle => 'Vehicle Failures';
  @override
  String get repairCategoryElectric => 'Electrical & Electronics';
  @override
  String get repairCategoryBasic => 'Basic Repairs';

  @override
  String get healthMonitor => 'Vital Signs Guide';
  @override
  String get healthMonitorSubtitle => 'Pulse · Shock signs · Hypothermia · Crisis protocols';
  @override
  String get healthMonitorInfo => 'Health assessment and response guide for crisis situations.';
  @override
  String get healthCategoryVitals => 'Vital Signs';
  @override
  String get healthCategoryShock => 'Shock & Emergency';
  @override
  String get healthCategoryEnviron => 'Environmental Hazards';
}
