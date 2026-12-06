import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('tr')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sığınak'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Tactical Crisis Tool'**
  String get appTagline;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Fully offline · zero network permissions'**
  String get offline;

  /// No description provided for @emergencyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Emergency Numbers'**
  String get emergencyNumbers;

  /// No description provided for @emergencyNumbersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency lines — TR, EU, US and global numbers'**
  String get emergencyNumbersSubtitle;

  /// No description provided for @firstAid.
  ///
  /// In en, this message translates to:
  /// **'First Aid'**
  String get firstAid;

  /// No description provided for @firstAidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Decision tree — unconscious, bleeding, burns, choking...'**
  String get firstAidSubtitle;

  /// No description provided for @disasterProtocols.
  ///
  /// In en, this message translates to:
  /// **'Disaster Protocols'**
  String get disasterProtocols;

  /// No description provided for @disasterProtocolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Earthquake · Flood · Fire · Conflict · Chemical · Cold'**
  String get disasterProtocolsSubtitle;

  /// No description provided for @survivalGuide.
  ///
  /// In en, this message translates to:
  /// **'Survival Guide'**
  String get survivalGuide;

  /// No description provided for @survivalGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Water · Shelter · Fire · Signaling — fully offline library'**
  String get survivalGuideSubtitle;

  /// No description provided for @bugOutBag.
  ///
  /// In en, this message translates to:
  /// **'Bug-Out Bag'**
  String get bugOutBag;

  /// No description provided for @bugOutBagSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency bag checklist — progress tracked, saved'**
  String get bugOutBagSubtitle;

  /// No description provided for @psychSupport.
  ///
  /// In en, this message translates to:
  /// **'Psychological Support'**
  String get psychSupport;

  /// No description provided for @psychSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Box breathing 4-4-4-4 — panic control animation'**
  String get psychSupportSubtitle;

  /// No description provided for @journal.
  ///
  /// In en, this message translates to:
  /// **'Private Journal'**
  String get journal;

  /// No description provided for @journalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AES-256 encrypted personal notes — PIN protected'**
  String get journalSubtitle;

  /// No description provided for @tacticalTools.
  ///
  /// In en, this message translates to:
  /// **'Tactical Tools'**
  String get tacticalTools;

  /// No description provided for @tacticalToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Morse SOS · Red-light mode · Tourniquet timer'**
  String get tacticalToolsSubtitle;

  /// No description provided for @sensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors & Compass'**
  String get sensors;

  /// No description provided for @sensorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compass · Barometer · Accelerometer · Fall detection'**
  String get sensorsSubtitle;

  /// No description provided for @bleMessaging.
  ///
  /// In en, this message translates to:
  /// **'Mesh Messaging'**
  String get bleMessaging;

  /// No description provided for @bleMessagingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BLE offline messaging — no internet needed'**
  String get bleMessagingSubtitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language · Theme · Battery mode'**
  String get settingsSubtitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark (Default)'**
  String get darkTheme;

  /// No description provided for @redLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Red-Light Mode'**
  String get redLightTheme;

  /// No description provided for @batterySaving.
  ///
  /// In en, this message translates to:
  /// **'Battery Saving Mode'**
  String get batterySaving;

  /// No description provided for @batterySavingDesc.
  ///
  /// In en, this message translates to:
  /// **'Reduces sensor polling and screen brightness'**
  String get batterySavingDesc;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @turkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get turkish;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @new_.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get new_;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create PIN'**
  String get createPin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinMismatch;

  /// No description provided for @pinTooShort.
  ///
  /// In en, this message translates to:
  /// **'PIN must be at least 4 digits'**
  String get pinTooShort;

  /// No description provided for @incorrectPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Try again.'**
  String get incorrectPin;

  /// No description provided for @journalProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect Your Journal'**
  String get journalProtect;

  /// No description provided for @journalProtectDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a PIN to encrypt your entries with AES-256.'**
  String get journalProtectDesc;

  /// No description provided for @journalLocked.
  ///
  /// In en, this message translates to:
  /// **'Enter Your PIN'**
  String get journalLocked;

  /// No description provided for @journalLockedDesc.
  ///
  /// In en, this message translates to:
  /// **'Your journal is encrypted. Enter your PIN to unlock.'**
  String get journalLockedDesc;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get newEntry;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noEntries;

  /// No description provided for @noEntriesDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to write your first encrypted entry.'**
  String get noEntriesDesc;

  /// No description provided for @writeHere.
  ///
  /// In en, this message translates to:
  /// **'Write your thoughts here...'**
  String get writeHere;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete Entry?'**
  String get deleteEntry;

  /// No description provided for @deleteEntryDesc.
  ///
  /// In en, this message translates to:
  /// **'This entry is permanently deleted and cannot be recovered.'**
  String get deleteEntryDesc;

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'copied to clipboard'**
  String get copyNumber;

  /// No description provided for @tapToCopy.
  ///
  /// In en, this message translates to:
  /// **'TAP ANY NUMBER TO COPY'**
  String get tapToCopy;

  /// No description provided for @sosCannotCall.
  ///
  /// In en, this message translates to:
  /// **'Can\'t call? Try SMS or WhatsApp.\nAlways memorize your local emergency number.'**
  String get sosCannotCall;

  /// No description provided for @breatheIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe In'**
  String get breatheIn;

  /// No description provided for @hold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get hold;

  /// No description provided for @breatheOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe Out'**
  String get breatheOut;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @boxBreathing.
  ///
  /// In en, this message translates to:
  /// **'Box Breathing  4-4-4-4'**
  String get boxBreathing;

  /// No description provided for @boxBreathingDesc.
  ///
  /// In en, this message translates to:
  /// **'Used by military and emergency responders to reduce acute stress'**
  String get boxBreathingDesc;

  /// No description provided for @tourniquetTimer.
  ///
  /// In en, this message translates to:
  /// **'Tourniquet Timer'**
  String get tourniquetTimer;

  /// No description provided for @tourniquetAlert.
  ///
  /// In en, this message translates to:
  /// **'TOURNIQUET ALERT'**
  String get tourniquetAlert;

  /// No description provided for @tourniquetAlertDesc.
  ///
  /// In en, this message translates to:
  /// **'15 minutes have elapsed.\n\nLoosen the tourniquet for 1–2 minutes to restore circulation, then re-tighten if bleeding continues.\n\nSeek emergency medical care immediately.'**
  String get tourniquetAlertDesc;

  /// No description provided for @start15min.
  ///
  /// In en, this message translates to:
  /// **'Start 15-Minute Alert'**
  String get start15min;

  /// No description provided for @cancelTimer.
  ///
  /// In en, this message translates to:
  /// **'Cancel Timer'**
  String get cancelTimer;

  /// No description provided for @restart15min.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart15min;

  /// No description provided for @morseSOS.
  ///
  /// In en, this message translates to:
  /// **'Morse SOS'**
  String get morseSOS;

  /// No description provided for @morseSOSDesc.
  ///
  /// In en, this message translates to:
  /// **'Flashes torch in SOS pattern ··· — — — ··· continuously.'**
  String get morseSOSDesc;

  /// No description provided for @startSOS.
  ///
  /// In en, this message translates to:
  /// **'Start SOS Signal'**
  String get startSOS;

  /// No description provided for @stopSOS.
  ///
  /// In en, this message translates to:
  /// **'Stop SOS Signal'**
  String get stopSOS;

  /// No description provided for @transmitting.
  ///
  /// In en, this message translates to:
  /// **'TRANSMITTING'**
  String get transmitting;

  /// No description provided for @redLightMode.
  ///
  /// In en, this message translates to:
  /// **'Red-Light Mode'**
  String get redLightMode;

  /// No description provided for @redLightModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Night vision — switches entire UI to pure red / black.'**
  String get redLightModeDesc;

  /// No description provided for @compass.
  ///
  /// In en, this message translates to:
  /// **'Compass'**
  String get compass;

  /// No description provided for @altitude.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get altitude;

  /// No description provided for @pressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get pressure;

  /// No description provided for @acceleration.
  ///
  /// In en, this message translates to:
  /// **'Acceleration'**
  String get acceleration;

  /// No description provided for @fallDetected.
  ///
  /// In en, this message translates to:
  /// **'FALL DETECTED'**
  String get fallDetected;

  /// No description provided for @bleScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning for nearby devices...'**
  String get bleScanning;

  /// No description provided for @bleSend.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get bleSend;

  /// No description provided for @bleNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No nearby devices found'**
  String get bleNoDevices;

  /// No description provided for @bleMessage.
  ///
  /// In en, this message translates to:
  /// **'Emergency Message'**
  String get bleMessage;

  /// No description provided for @readiness.
  ///
  /// In en, this message translates to:
  /// **'Emergency Bag Readiness'**
  String get readiness;

  /// No description provided for @itemsRemaining.
  ///
  /// In en, this message translates to:
  /// **'items remaining — tap to check off.'**
  String get itemsRemaining;

  /// No description provided for @bagReady.
  ///
  /// In en, this message translates to:
  /// **'Your bag is fully ready!'**
  String get bagReady;

  /// No description provided for @resetChecklist.
  ///
  /// In en, this message translates to:
  /// **'Reset Checklist?'**
  String get resetChecklist;

  /// No description provided for @resetDesc.
  ///
  /// In en, this message translates to:
  /// **'All checkmarks will be cleared.'**
  String get resetDesc;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @selectEmergency.
  ///
  /// In en, this message translates to:
  /// **'Select emergency type:'**
  String get selectEmergency;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get stepOf;

  /// No description provided for @ofWord.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get ofWord;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @whatHappens.
  ///
  /// In en, this message translates to:
  /// **'What happens?'**
  String get whatHappens;

  /// No description provided for @danger.
  ///
  /// In en, this message translates to:
  /// **'DANGER — Area is NOT safe.'**
  String get danger;

  /// No description provided for @dangerDesc.
  ///
  /// In en, this message translates to:
  /// **'• Do NOT approach the victim.\n• Ensure YOUR safety first.\n• Move to a safe location.\n• Call emergency services.'**
  String get dangerDesc;

  /// No description provided for @returnToCategories.
  ///
  /// In en, this message translates to:
  /// **'Return to Categories'**
  String get returnToCategories;

  /// No description provided for @searchGuide.
  ///
  /// In en, this message translates to:
  /// **'Search guide...'**
  String get searchGuide;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results for'**
  String get noResults;

  /// No description provided for @procedureComplete.
  ///
  /// In en, this message translates to:
  /// **'Procedure complete.'**
  String get procedureComplete;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required for flashlight.\nPlease grant it in Settings.'**
  String get permissionRequired;

  /// No description provided for @approaching15.
  ///
  /// In en, this message translates to:
  /// **'⚠ Approaching 15 min — prepare to loosen'**
  String get approaching15;

  /// No description provided for @tourniquetWarning.
  ///
  /// In en, this message translates to:
  /// **'Loosen every 15 min to prevent permanent tissue damage.'**
  String get tourniquetWarning;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @morseReference.
  ///
  /// In en, this message translates to:
  /// **'Morse Code Reference'**
  String get morseReference;

  /// No description provided for @phases.
  ///
  /// In en, this message translates to:
  /// **'phases'**
  String get phases;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'steps'**
  String get steps;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'v6.0'**
  String get version;

  // ── Repair Guide ──────────────────────────────────────────────────────────
  String get repairGuide;
  String get repairGuideSubtitle;
  String get repairGuideInfo;
  String get repairCategoryVehicle;
  String get repairCategoryElectric;
  String get repairCategoryBasic;

  // ── Health Monitor ────────────────────────────────────────────────────────
  String get healthMonitor;
  String get healthMonitorSubtitle;
  String get healthMonitorInfo;
  String get healthCategoryVitals;
  String get healthCategoryShock;
  String get healthCategoryEnviron;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
