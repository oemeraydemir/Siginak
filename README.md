# Sığınak v2 — Tactical Crisis Tool

Offline-first Flutter app. All guides work without internet; the INTERNET permission is used only for the optional online radio streams and Google Play Billing.

## Kurulum (Setup)

### Gereksinimler
- Flutter SDK 3.2.0+
- Java 17+ (Gradle 8.7 requires Java 17)
- Android minSdk 23 / iOS 15.0+

### Adımlar
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Özellikler (Features)

| Modül | Açıklama |
|-------|----------|
| 🚑 First Aid | Interactive decision tree with checkbox guided actions |
| 💧 Survival Guide | Searchable offline library with ExpansionTile |
| 🧠 Psychological Support | Box breathing 4-4-4-4 with animated circle |
| 🔐 Private Journal | AES-256-CBC + PBKDF2 encrypted notes |
| 🔴 Red-Light Mode | Night vision mode — pure red/black UI |
| 🔦 Morse SOS | Flashlight SOS pattern (··· — — — ···) |
| ⏱ Tourniquet Clock | Elapsed-time counter since application (tourniquets are NOT loosened in the field) |

## Build Fixes (Phase 1)
- AGP 8.3.2 + Gradle 8.7
- Java 17 compile target
- Isar namespace fix in root build.gradle subprojects block
- Provider pattern for global Red-Light mode state

## Architecture
- Flutter 3.x / Dart 3.x, null-safe
- Provider for ThemeProvider (red-light mode)
- Isar 3.1.0 local database
- flutter_secure_storage for PIN salt + verification token
- AES-256-CBC encryption, PBKDF2-HmacSHA256, 10k iterations, 32-byte key, 16-byte salt+IV
