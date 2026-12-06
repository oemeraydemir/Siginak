import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Global state for Red-Light / Standard Dark mode toggle.
class ThemeProvider extends ChangeNotifier {
  bool _redLightMode = false;

  bool get isRedLightMode => _redLightMode;

  void toggleRedLightMode() {
    _redLightMode = !_redLightMode;
    notifyListeners();
    HapticFeedback.mediumImpact();
  }

  // ── Colour tokens ──────────────────────────────────────────────────────────

  Color get background =>
      _redLightMode ? const Color(0xFF0A0000) : const Color(0xFF0D0D0D);
  Color get surface =>
      _redLightMode ? const Color(0xFF1A0000) : const Color(0xFF1A1A1A);
  Color get border =>
      _redLightMode ? const Color(0xFF3A0000) : const Color(0xFF2A2A2A);
  Color get primary =>
      _redLightMode ? const Color(0xFFFF1100) : const Color(0xFFE53935);
  Color get secondary =>
      _redLightMode ? const Color(0xFFCC2200) : const Color(0xFF1E88E5);
  Color get textPrimary =>
      _redLightMode ? const Color(0xFFFF4422) : Colors.white;
  Color get textSecondary =>
      _redLightMode ? const Color(0xFFAA2200) : const Color(0xFF888888);
  Color get accent =>
      _redLightMode ? const Color(0xFFFF2200) : const Color(0xFF43A047);

  ThemeData buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        error: const Color(0xFFCF6679),
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: textPrimary, fontSize: 18),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 16),
        titleLarge: TextStyle(
            color: textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      useMaterial3: true,
    );
  }
}
