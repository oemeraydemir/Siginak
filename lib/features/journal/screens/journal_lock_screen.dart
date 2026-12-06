import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/security/encryption_service.dart';
import 'journal_entries_screen.dart';

class JournalLockScreen extends StatefulWidget {
  const JournalLockScreen({super.key});

  @override
  State<JournalLockScreen> createState() => _JournalLockScreenState();
}

class _JournalLockScreenState extends State<JournalLockScreen> {
  String _t(String tr, String en, String de) {
    final lang = context.read<LocaleProvider>().locale.languageCode;
    return lang == 'tr' ? tr : (lang == 'de' ? de : en);
  }

  final _encryptionService = EncryptionService();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hasPinSet = false;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _checkPinStatus() async {
    final hasPin = await _encryptionService.hasPinSet();
    if (mounted)
      setState(() {
        _hasPinSet = hasPin;
        _loading = false;
      });
  }

  Future<void> _createPin() async {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = _t('Lütfen bir PIN girin.', 'Please enter a PIN.', 'Bitte geben Sie eine PIN ein.'));
      return;
    }
    if (pin.length < 6) {
      setState(() => _error = _t('PIN en az 6 karakter olmalı.', 'PIN must be at least 6 characters.', 'Die PIN muss mindestens 6 Zeichen haben.'));
      return;
    }
    if (pin != confirm) {
      setState(() => _error = _t('PIN\'ler eşleşmiyor.', 'PINs do not match.', 'Die PINs stimmen nicht überein.'));
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _encryptionService.deriveAndStoreKey(pin);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              JournalEntriesScreen(encryptionService: _encryptionService),
        ),
      );
    } catch (_) {
      setState(() {
        _busy = false;
        _error = _t('PIN oluşturulamadı. Tekrar deneyin.', 'Failed to create PIN. Try again.', 'PIN konnte nicht erstellt werden. Bitte erneut versuchen.');
      });
    }
  }

  Future<void> _verifyPin() async {
    final pin = _pinController.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = _t('Lütfen PIN\'inizi girin.', 'Please enter your PIN.', 'Bitte geben Sie Ihre PIN ein.'));
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final valid = await _encryptionService.verifyPin(pin);
    if (!mounted) return;

    if (valid) {
      HapticFeedback.mediumImpact();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              JournalEntriesScreen(encryptionService: _encryptionService),
        ),
      );
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _busy = false;
        _error = _t('PIN yanlış. Tekrar deneyin.', 'Incorrect PIN. Try again.', 'Falsche PIN. Bitte erneut versuchen.');
        _pinController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(title: Text(_t('Şifreli Günlük', 'Private Journal', 'Privates Tagebuch'))),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: tp.primary))
          : _hasPinSet
              ? _buildVerify(tp)
              : _buildCreate(tp),
    );
  }

  Widget _buildCreate(ThemeProvider tp) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Icon(Icons.lock_outline, color: tp.secondary, size: 64),
            const SizedBox(height: 24),
            Text(_t('Günlüğünü Koru', 'Protect Your Journal', 'Schützen Sie Ihr Tagebuch'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: tp.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(_t('Girişlerini AES-256 ile şifrelemek için bir PIN oluştur. PIN unutulursa girişler kurtarılamaz; PIN\'i güvenli bir yere not et. Uzun ve tahmin edilmesi zor bir PIN daha güvenlidir.', 'Create a PIN to encrypt your entries with AES-256. If you forget the PIN, entries cannot be recovered, so keep it somewhere safe. A longer, harder-to-guess PIN is more secure.', 'Erstellen Sie eine PIN, um Ihre Einträge mit AES-256 zu verschlüsseln. Bei vergessener PIN lassen sich die Einträge nicht wiederherstellen; bewahren Sie sie sicher auf. Eine längere, schwer zu erratende PIN ist sicherer.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: tp.textSecondary, fontSize: 15, height: 1.5)),
            const SizedBox(height: 40),
            _PinField(
                tp: tp,
                controller: _pinController,
                label: _t('PIN oluştur', 'Create PIN', 'PIN erstellen'),
                hint: _t('En az 6 karakter', 'Minimum 6 characters', 'Mindestens 6 Zeichen')),
            const SizedBox(height: 16),
            _PinField(
                tp: tp,
                controller: _confirmController,
                label: _t('PIN\'i doğrula', 'Confirm PIN', 'PIN bestätigen'),
                hint: _t('PIN\'i tekrar girin', 'Re-enter your PIN', 'PIN erneut eingeben')),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _ErrorBanner(tp: tp, message: _error!)
            ],
            const SizedBox(height: 32),
            _SubmitButton(
                tp: tp,
                label: _t('Oluştur ve aç', 'Create & Unlock', 'Erstellen & öffnen'),
                loading: _busy,
                onPressed: _createPin,
                color: tp.secondary),
          ],
        ),
      );

  Widget _buildVerify(ThemeProvider tp) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Icon(Icons.lock, color: tp.primary, size: 64),
            const SizedBox(height: 24),
            Text(_t('PIN\'ini Gir', 'Enter Your PIN', 'PIN eingeben'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: tp.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(_t('Günlüğün şifreli. Açmak için PIN\'ini gir.', 'Your journal is encrypted. Enter your PIN to unlock.', 'Ihr Tagebuch ist verschlüsselt. Geben Sie zum Öffnen Ihre PIN ein.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: tp.textSecondary, fontSize: 15, height: 1.5)),
            const SizedBox(height: 40),
            _PinField(
                tp: tp,
                controller: _pinController,
                label: 'PIN',
                hint: _t('PIN\'ini gir', 'Enter your PIN', 'PIN eingeben')),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _ErrorBanner(tp: tp, message: _error!)
            ],
            const SizedBox(height: 32),
            _SubmitButton(
                tp: tp,
                label: _t('Günlüğü aç', 'Unlock Journal', 'Tagebuch öffnen'),
                loading: _busy,
                onPressed: _verifyPin,
                color: tp.primary),
          ],
        ),
      );
}

class _PinField extends StatelessWidget {
  final ThemeProvider tp;
  final TextEditingController controller;
  final String label;
  final String hint;

  const _PinField(
      {required this.tp,
      required this.controller,
      required this.label,
      required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 20,
      style: TextStyle(color: tp.textPrimary, fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: tp.textSecondary),
        hintStyle: TextStyle(color: tp.textSecondary.withValues(alpha: 0.5)),
        counterStyle: TextStyle(color: tp.textSecondary),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tp.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tp.secondary, width: 2),
        ),
        filled: true,
        fillColor: tp.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final ThemeProvider tp;
  final String message;
  const _ErrorBanner({required this.tp, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D0000),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tp.primary.withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        Icon(Icons.error_outline, color: tp.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(
            child: Text(message,
                style: TextStyle(
                    color: tp.primary.withValues(alpha: 0.9), fontSize: 14))),
      ]),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final ThemeProvider tp;
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  final Color color;

  const _SubmitButton({
    required this.tp,
    required this.label,
    required this.loading,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color.withValues(alpha: 0.4),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Text(label,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
