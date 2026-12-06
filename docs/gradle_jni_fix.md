# Gradle JNI Native Library Hatası — Çözüm

## Hata
```
Could not initialize native services.
Could not extract native JNI library.
```

Bu hata **kod sorunu değil** — Gradle cache bozulması veya JDK yolu sorunu.

---

## Çözüm 1 — Gradle Cache Temizle (İlk dene, genellikle çözer)

```powershell
# Windows PowerShell'de:
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches"
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\wrapper\dists"
```

Sonra tekrar:
```powershell
flutter clean
flutter pub get
flutter run
```

---

## Çözüm 2 — Flutter Embedded Java Kullan (En güvenilir)

Flutter kendi JDK'sını içeriyor. Android Studio veya sistem JDK yerine bunu zorla:

```powershell
# Flutter'ın kendi Java'sını bul
flutter doctor -v | findstr "Java"
```

Genellikle şu yolda:
`C:\Users\<kullanıcı>\AppData\Local\Programs\flutter\bin\cache\artifacts\engine\windows-x64\jdk\`

### android/gradle.properties dosyasını düzenle:

`android/gradle.properties` dosyasına şunu ekle:
```properties
org.gradle.java.home=C:\\Users\\<kullanıcı_adın>\\AppData\\Local\\Programs\\flutter\\bin\\cache\\artifacts\\engine\\windows-x64\\jdk
```

Veya Android Studio JDK yolunu kullan:
```properties
org.gradle.java.home=C:\\Program Files\\Android\\Android Studio\\jbr
```

---

## Çözüm 3 — JAVA_HOME Kontrol Et

```powershell
echo $env:JAVA_HOME
java -version
```

Java 17 veya üzeri gerekli. Farklı sürüm varsa:

```powershell
# Flutter doctor ile tam bilgi al
flutter doctor -v
```

---

## Çözüm 4 — Gradle Wrapper Yeniden İndir

```powershell
cd C:\Projects\Siginak\android
.\gradlew.bat wrapper --gradle-version 8.14.2
```

---

## Çözüm 5 — gradle-wrapper.properties Manuel Güncelle

`android/gradle/wrapper/gradle-wrapper.properties` içinde:
```properties
distributionUrl=https\://services.gradle.org/distributions/gradle-8.14.2-all.zip
```

Sonra Gradle cache temizleyip tekrar dene.

---

## Hızlı Teşhis

```powershell
flutter doctor -v
```

Çıktıda şunlara bak:
- ✗ veya ! işaretleri
- Java version
- Android toolchain durumu

---

## En Sık Çalışan Kombinasyon

```powershell
# 1. Gradle cache sil
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches"
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\wrapper\dists"

# 2. Proje temizle
flutter clean

# 3. Bağımlılıkları yeniden indir
flutter pub get

# 4. Çalıştır
flutter run
```
