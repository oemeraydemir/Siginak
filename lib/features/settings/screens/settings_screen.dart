import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/review_service.dart';
import '../../../core/services/share_service.dart';
import '../../premium/providers/premium_provider.dart';
import '../../premium/screens/premium_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lp = context.watch<LocaleProvider>();
    final pp = context.watch<PremiumProvider>();

    String t(String tr, String en, String de) =>
        lp.locale.languageCode == 'tr'
            ? tr
            : lp.locale.languageCode == 'de'
                ? de
                : en;

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
          title:
              Text(t('Ayarlar', 'Settings', 'Einstellungen'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Premium banner ────────────────────────────────────────────
          if (!pp.isPro) ...[
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PremiumScreen())),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: tp.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: tp.primary.withValues(alpha: 0.4)),
                ),
                child: Row(children: [
                  Icon(Icons.shield, color: tp.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                          t('Sığınak Pro\'ya Geç', 'Upgrade to Pro',
                              'Upgrade auf Pro'),
                          style: TextStyle(
                              color: tp.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                      Text(
                          t('Tüm özellikler · Reklamsız',
                              'All features · Ad-free', 'Alle Funktionen'),
                          style: TextStyle(
                              color: tp.textSecondary, fontSize: 12)),
                    ]),
                  ),
                  Icon(Icons.chevron_right,
                      color: tp.primary, size: 20),
                ]),
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF43A047).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFF43A047).withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.verified,
                    color: Color(0xFF43A047), size: 28),
                const SizedBox(width: 12),
                Text(
                    t('Pro Kullanıcı', 'Pro Member', 'Pro-Mitglied'),
                    style: const TextStyle(
                        color: Color(0xFF43A047),
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
              ]),
            ),
            const SizedBox(height: 20),
          ],

          // ── Aileni Davet Et / Değerlendir ───────────────────────────────
          _SectionHeader(
              tp: tp,
              title: t('💬 Topluluk', '💬 Community', '💬 Community')),
          _SettingsCard(
            tp: tp,
            child: Column(children: [
              ListTile(
                onTap: () => ShareService.shareApp(),
                leading: Icon(Icons.ios_share, color: tp.primary),
                title: Text(
                    t('Sığınak\'ı Paylaş', 'Share Sığınak', 'Sığınak teilen'),
                    style: TextStyle(color: tp.textPrimary, fontSize: 15)),
                subtitle: Text(
                    t('Ailenle ve arkadaşlarınla paylaş',
                        'Share with family and friends',
                        'Mit Familie und Freunden teilen'),
                    style:
                        TextStyle(color: tp.textSecondary, fontSize: 12)),
                trailing: Icon(Icons.chevron_right,
                    color: tp.textSecondary, size: 18),
              ),
              Divider(color: tp.border, height: 1),
              ListTile(
                onTap: () => ReviewService.openStoreListing(),
                leading: const Icon(Icons.star_rate_rounded,
                    color: Color(0xFFFFB300)),
                title: Text(
                    t('Bizi Değerlendir', 'Rate Us', 'Bewerte uns'),
                    style: TextStyle(color: tp.textPrimary, fontSize: 15)),
                subtitle: Text(
                    t('Play Store\'da 5 yıldız bırak',
                        'Leave 5 stars on Play Store',
                        'Gib 5 Sterne im Play Store'),
                    style:
                        TextStyle(color: tp.textSecondary, fontSize: 12)),
                trailing: Icon(Icons.chevron_right,
                    color: tp.textSecondary, size: 18),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Dil ──────────────────────────────────────────────────────
          _SectionHeader(
              tp: tp,
              title: t('🌐 Dil', '🌐 Language', '🌐 Sprache')),
          _SettingsCard(
            tp: tp,
            child: Column(children: [
              _LangTile(
                tp: tp,
                flag: '🇹🇷',
                label: 'Türkçe',
                selected: lp.locale.languageCode == 'tr',
                onTap: () => lp.setLocale(const Locale('tr')),
              ),
              _LangTile(
                tp: tp,
                flag: '🇬🇧',
                label: 'English',
                selected: lp.locale.languageCode == 'en',
                onTap: () => lp.setLocale(const Locale('en')),
              ),
              _LangTile(
                tp: tp,
                flag: '🇩🇪',
                label: 'Deutsch',
                selected: lp.locale.languageCode == 'de',
                onTap: () => lp.setLocale(const Locale('de')),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Tema ─────────────────────────────────────────────────────
          _SectionHeader(
              tp: tp,
              title: t('🎨 Tema', '🎨 Theme', '🎨 Design')),
          _SettingsCard(
            tp: tp,
            child: SwitchListTile(
              value: tp.isRedLightMode,
              activeThumbColor: const Color(0xFFFF1100),
              onChanged: (_) => tp.toggleRedLightMode(),
              title: Text(
                  t('Kırmızı Işık Modu', 'Red-Light Mode', 'Rotlicht-Modus'),
                  style: TextStyle(color: tp.textPrimary, fontSize: 16)),
              subtitle: Text(
                  t('Gece görüş modu', 'Night vision mode',
                      'Nachtsichtmodus'),
                  style:
                      TextStyle(color: tp.textSecondary, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 20),

          // ── Yasal ────────────────────────────────────────────────────
          _SectionHeader(
              tp: tp,
              title: t('📄 Yasal', '📄 Legal', '📄 Rechtliches')),
          _SettingsCard(
            tp: tp,
            child: Column(children: [
              _LinkTile(
                tp: tp,
                label: t('Gizlilik Politikası', 'Privacy Policy',
                    'Datenschutzerklärung'),
                url: 'https://siginak.app/privacy',
              ),
              Divider(color: tp.border, height: 1),
              _LinkTile(
                tp: tp,
                label: t('Kullanım Koşulları', 'Terms of Use',
                    'Nutzungsbedingungen'),
                url: 'https://siginak.app/terms',
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Uygulama Bilgisi ──────────────────────────────────────────
          _SectionHeader(
              tp: tp,
              title: t('ℹ️ Hakkında', 'ℹ️ About', 'ℹ️ Über')),
          _SettingsCard(
            tp: tp,
            child: Column(children: [
              _InfoRow(tp: tp, label: 'App', value: 'Sığınak'),
              _InfoRow(
                  tp: tp,
                  label: t('Sürüm', 'Version', 'Version'),
                  value: _version.isEmpty ? '6.0.0' : _version),
              _InfoRow(
                  tp: tp,
                  label: t('Plan', 'Plan', 'Plan'),
                  value: pp.isPro ? 'Pro' : 'Free'),
              _InfoRow(
                  tp: tp,
                  label: t('Mod', 'Mode', 'Modus'),
                  value: t('100% Çevrimdışı', '100% Offline',
                      '100% Offline')),
              _InfoRow(
                  tp: tp,
                  label: t('Şifreleme', 'Encryption', 'Verschlüsselung'),
                  value: 'AES-256-CBC + PBKDF2'),
              _InfoRow(
                  tp: tp,
                  label: t('Depolama', 'Storage', 'Speicher'),
                  value: t('Sadece Yerel', 'Local Only', 'Nur Lokal')),
            ]),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              t(
                'Kriz anlarında yanında, her zaman.',
                'By your side in times of crisis.',
                'An Ihrer Seite in Krisenzeiten.',
              ),
              style: TextStyle(
                  color: tp.textSecondary.withValues(alpha: 0.5),
                  fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Yardımcı widget'lar ───────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final ThemeProvider tp;
  final String title;
  const _SectionHeader({required this.tp, required this.title});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(title,
            style: TextStyle(
                color: tp.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      );
}

class _SettingsCard extends StatelessWidget {
  final ThemeProvider tp;
  final Widget child;
  const _SettingsCard({required this.tp, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: tp.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tp.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: child,
        ),
      );
}

class _LangTile extends StatelessWidget {
  final ThemeProvider tp;
  final String flag, label;
  final bool selected;
  final VoidCallback onTap;

  const _LangTile({
    required this.tp,
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Text(flag, style: const TextStyle(fontSize: 24)),
        title: Text(label,
            style: TextStyle(
                color: selected ? tp.primary : tp.textPrimary,
                fontSize: 16,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal)),
        trailing: selected
            ? Icon(Icons.check_circle, color: tp.primary, size: 22)
            : Icon(Icons.radio_button_unchecked,
                color: tp.border, size: 22),
      );
}

class _LinkTile extends StatelessWidget {
  final ThemeProvider tp;
  final String label;
  final String url;
  const _LinkTile(
      {required this.tp, required this.label, required this.url});

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        title: Text(label,
            style: TextStyle(color: tp.textPrimary, fontSize: 15)),
        trailing: Icon(Icons.open_in_new,
            color: tp.textSecondary, size: 16),
      );
}

class _InfoRow extends StatelessWidget {
  final ThemeProvider tp;
  final String label, value;
  const _InfoRow(
      {required this.tp, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style:
                      TextStyle(color: tp.textSecondary, fontSize: 14)),
              Text(value,
                  style: TextStyle(
                      color: tp.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ]),
      );
}
