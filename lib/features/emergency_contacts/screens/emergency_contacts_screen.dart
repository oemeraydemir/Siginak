import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/emergency_contacts_repository.dart';
import '../models/emergency_contact.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final _repo = EmergencyContactsRepository();
  List<EmergencyRegion>? _regions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  String? _loadedLanguageCode;

  void _load() {
    final languageCode = context.read<LocaleProvider>().locale.languageCode;
    if (_loadedLanguageCode == languageCode) return;
    _loadedLanguageCode = languageCode;
    _repo.loadRegions(languageCode).then((r) {
      if (mounted) setState(() => _regions = r);
    });
  }

  String _t(String tr, String en, String de) {
    final l = _loadedLanguageCode;
    return l == 'tr' ? tr : (l == 'de' ? de : en);
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: const Color(0xFF1E1E1E),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _copyNumber(String number) {
    Clipboard.setData(ClipboardData(text: number));
    HapticFeedback.mediumImpact();
    _toast(_t('$number panoya kopyalandı', '$number copied to clipboard',
        '$number in die Zwischenablage kopiert'));
  }

  /// Telefon uygulamasını numara girilmiş olarak açar; aramayı kullanıcı başlatır.
  Future<void> _call(String number) async {
    HapticFeedback.mediumImpact();
    final clean = number.replaceAll(RegExp(r'[^0-9+]'), '');
    bool ok = false;
    try {
      ok = await launchUrl(Uri(scheme: 'tel', path: clean));
    } catch (_) {}
    if (!ok && mounted) {
      Clipboard.setData(ClipboardData(text: number));
      _toast(_t(
          'Arama başlatılamadı. Numara panoya kopyalandı: $number',
          'Could not start the call. Number copied: $number',
          'Anruf konnte nicht gestartet werden. Nummer kopiert: $number'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    context.watch<LocaleProvider>();
    _load();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(title: Text(l10n.emergencyNumbers)),
      body: _regions == null
          ? Center(child: CircularProgressIndicator(color: tp.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // SOS Banner
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D0000),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: const Color(0xFFE53935), width: 2),
                  ),
                  child: Column(
                    children: [
                      const Text('🆘', style: TextStyle(fontSize: 36)),
                      const SizedBox(height: 8),
                      Text(
                        _t(
                            'Arayamıyorsanız mesaj yazmayı veya yakınlarınızdan yardım istemeyi deneyin. Bulunduğunuz yerin acil numarasını ezberleyin.',
                            'If you cannot call, try a text message or ask someone nearby for help. Memorise your local emergency number.',
                            'Wenn Sie nicht anrufen können, versuchen Sie eine Textnachricht oder bitten Sie jemanden in der Nähe um Hilfe. Merken Sie sich die Notrufnummer vor Ort.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFFCCCCCC),
                            fontSize: 14,
                            height: 1.5),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _t('DOKUN: ARA · UZUN BAS: KOPYALA', 'TAP: CALL · LONG PRESS: COPY',
                            'TIPPEN: ANRUFEN · LANG DRÜCKEN: KOPIEREN'),
                        style: const TextStyle(
                          color: Color(0xFFE53935),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                for (final region in _regions!) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10, top: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 20,
                          decoration: BoxDecoration(
                            color: tp.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          region.region,
                          style: TextStyle(
                            color: tp.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...region.contacts.map((contact) => _ContactTile(
                        tp: tp,
                        contact: contact,
                        onTap: () => _call(contact.number),
                        onLongPress: () => _copyNumber(contact.number),
                      )),
                  const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final ThemeProvider tp;
  final EmergencyContact contact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ContactTile(
      {required this.tp,
      required this.contact,
      required this.onTap,
      required this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: tp.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tp.border),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 48,
              decoration: BoxDecoration(
                color: tp.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  contact.number,
                  style: TextStyle(
                    color: tp.primary,
                    fontSize: contact.number.length > 5 ? 14 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name,
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(contact.description,
                      style: TextStyle(
                          color: tp.textSecondary, fontSize: 13, height: 1.3)),
                ],
              ),
            ),
            Icon(Icons.call, color: tp.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
