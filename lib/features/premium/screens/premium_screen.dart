import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../providers/premium_provider.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final pp = context.watch<PremiumProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;

    String t(String tr, String en, String de) =>
        lang == 'tr' ? tr : lang == 'de' ? de : en;

    if (pp.isPro) return _ProAlreadyScreen(tp: tp, t: t);

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(t('Sığınak Pro', 'Sığınak Pro', 'Sığınak Pro')),
        leading: IconButton(
          icon: Icon(Icons.close, color: tp.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: tp.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tp.primary.withValues(alpha: 0.3)),
              ),
              child: Column(children: [
                Icon(Icons.shield, color: tp.primary, size: 52),
                const SizedBox(height: 10),
                Text(
                  t('Sığınak Pro\'ya Geç', 'Upgrade to Sığınak Pro',
                      'Upgrade auf Sığınak Pro'),
                  style: TextStyle(
                      color: tp.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  t(
                    'Tüm özelliklere sınırsız erişim, reklam yok.',
                    'Unlimited access to all features, no ads.',
                    'Unbegrenzter Zugang, keine Werbung.',
                  ),
                  style: TextStyle(color: tp.textSecondary, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ]),
            ),
            const SizedBox(height: 24),

            // Pro özellikler listesi
            Text(
              t('Pro Özellikler', 'Pro Features', 'Pro-Funktionen'),
              style: TextStyle(
                  color: tp.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._proFeatures(t).map((f) => _FeatureTile(tp: tp, feature: f)),
            const SizedBox(height: 24),

            // Hata mesajı
            if (pp.errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: const Color(0xFFE53935).withValues(alpha: 0.4)),
                ),
                child: Text(pp.errorMessage!,
                    style: const TextStyle(
                        color: Color(0xFFE53935), fontSize: 13)),
              ),

            // Ürün kartları
            if (pp.purchasePending)
              const Center(child: CircularProgressIndicator())
            else if (pp.products.isEmpty)
              _NoProductsCard(tp: tp, t: t)
            else ...[
              if (pp.lifetimeProduct != null)
                _ProductCard(
                  tp: tp,
                  title: t('Ömür Boyu Pro', 'Lifetime Pro', 'Lebenslang Pro'),
                  subtitle: t(
                      'Bir kez öde, sonsuza kadar kullan',
                      'Pay once, use forever',
                      'Einmal zahlen, für immer nutzen'),
                  price: pp.lifetimeProduct!.price,
                  badge: t('EN İYİ', 'BEST VALUE', 'BESTES ANGEBOT'),
                  badgeColor: const Color(0xFF43A047),
                  onTap: () => pp.buyLifetime(),
                ),
              const SizedBox(height: 10),
              if (pp.yearlyProduct != null)
                _ProductCard(
                  tp: tp,
                  title: t('Yıllık Pro', 'Yearly Pro', 'Jährlich Pro'),
                  subtitle: t(
                      'Her yıl yenilenir',
                      'Renews every year',
                      'Jährlich erneuert'),
                  price: pp.yearlyProduct!.price,
                  badge: null,
                  badgeColor: null,
                  onTap: () => pp.buyYearly(),
                ),
            ],

            const SizedBox(height: 20),

            // Restore
            Center(
              child: TextButton(
                onPressed: () => pp.restorePurchases(),
                child: Text(
                  t('Satın Almaları Geri Yükle', 'Restore Purchases',
                      'Käufe wiederherstellen'),
                  style:
                      TextStyle(color: tp.textSecondary, fontSize: 13),
                ),
              ),
            ),

            // Yasal linkler
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _LegalLink(
                  label: t('Gizlilik Politikası', 'Privacy Policy',
                      'Datenschutz'),
                  url: 'https://siginak.app/privacy'),
              Text(' · ',
                  style:
                      TextStyle(color: tp.textSecondary, fontSize: 12)),
              _LegalLink(
                  label: t(
                      'Kullanım Koşulları', 'Terms of Use', 'Nutzungsbedingungen'),
                  url: 'https://siginak.app/terms'),
            ]),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  List<String> _proFeatures(String Function(String, String, String) t) => [
        t('Sınırsız aile üyesi ekleme', 'Unlimited family members',
            'Unbegrenzte Familienmitglieder'),
        t('Şifreli günlükte sınırsız giriş',
            'Unlimited encrypted journal entries',
            'Unbegrenzte Tagebucheinträge'),
        t('Gelişmiş afet protokol paketi',
            'Advanced disaster protocol pack',
            'Erweitertes Katastrophenpaket'),
        t('PDF rapor dışa aktarma', 'PDF report export',
            'PDF-Bericht-Export'),
        t('Öncelikli güncelleme ve yeni özellikler',
            'Priority updates & new features',
            'Prioritäts-Updates & neue Funktionen'),
        t('Reklamsız deneyim', 'Ad-free experience', 'Werbefrei'),
      ];
}

class _ProAlreadyScreen extends StatelessWidget {
  final ThemeProvider tp;
  final String Function(String, String, String) t;
  const _ProAlreadyScreen({required this.tp, required this.t});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: tp.background,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.close, color: tp.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified, color: const Color(0xFF43A047), size: 72),
              const SizedBox(height: 16),
              Text(
                t('Pro Kullanıcısısın!', 'You\'re Pro!', 'Du bist Pro!'),
                style: TextStyle(
                    color: tp.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                t('Tüm özelliklere erişimin var.', 'You have full access.',
                    'Du hast vollen Zugang.'),
                style: TextStyle(color: tp.textSecondary, fontSize: 15),
              ),
            ],
          ),
        ),
      );
}

class _FeatureTile extends StatelessWidget {
  final ThemeProvider tp;
  final String feature;
  const _FeatureTile({required this.tp, required this.feature});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(Icons.check_circle, color: const Color(0xFF43A047), size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(feature,
                  style:
                      TextStyle(color: tp.textPrimary, fontSize: 14))),
        ]),
      );
}

class _ProductCard extends StatelessWidget {
  final ThemeProvider tp;
  final String title;
  final String subtitle;
  final String price;
  final String? badge;
  final Color? badgeColor;
  final VoidCallback onTap;

  const _ProductCard({
    required this.tp,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.badge,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tp.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: badge != null
                  ? tp.primary.withValues(alpha: 0.6)
                  : tp.border,
              width: badge != null ? 1.5 : 0.5,
            ),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: badgeColor!.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(badge!,
                            style: TextStyle(
                                color: badgeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    Text(title,
                        style: TextStyle(
                            color: tp.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: TextStyle(
                            color: tp.textSecondary, fontSize: 12)),
                  ]),
            ),
            const SizedBox(width: 12),
            Column(children: [
              Text(price,
                  style: TextStyle(
                      color: tp.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: tp.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Satın Al',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
            ]),
          ]),
        ),
      );
}

class _NoProductsCard extends StatelessWidget {
  final ThemeProvider tp;
  final String Function(String, String, String) t;
  const _NoProductsCard({required this.tp, required this.t});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tp.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tp.border),
        ),
        child: Text(
          t(
            'Ürünler yüklenemedi. İnternet bağlantını kontrol et ve tekrar dene.',
            'Could not load products. Check your internet connection and try again.',
            'Produkte konnten nicht geladen werden. Überprüfe deine Internetverbindung.',
          ),
          style: TextStyle(color: tp.textSecondary, fontSize: 13),
          textAlign: TextAlign.center,
        ),
      );
}

class _LegalLink extends StatelessWidget {
  final String label;
  final String url;
  const _LegalLink({required this.label, required this.url});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => launchUrl(Uri.parse(url),
            mode: LaunchMode.externalApplication),
        child: Text(label,
            style: const TextStyle(
                color: Color(0xFF1E88E5),
                fontSize: 12,
                decoration: TextDecoration.underline)),
      );
}
