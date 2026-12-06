# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Isar database
-keep class dev.isar.** { *; }
-keepclassmembers class * { @dev.isar.annotations.Collection *; }

# Google Play Billing
-keep class com.android.billingclient.** { *; }
-keep interface com.android.billingclient.** { *; }

# in_app_purchase Flutter plugin
-keep class io.flutter.plugins.inapppurchase.** { *; }

# Encryption / crypto
-keep class javax.crypto.** { *; }
-keep class java.security.** { *; }

# permission_handler
-keep class com.baseflow.permissionhandler.** { *; }

# flutter_blue_plus (BLE)
-keep class com.pauldemarco.flutter_blue.** { *; }

# Keep JSON serialization for models
-keepattributes Signature
-keepattributes *Annotation*
-keep class * implements java.io.Serializable { *; }

# Remove debug logs in release
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
}
