import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../core/utils/lang_helper.dart';
import '../../home/home_screen.dart';
import '../providers/premium_provider.dart';

/// Onboarding'den hemen sonra, uygulamayı ilk kez keşfetmeden ÖNCE
/// gösterilen tek seferlik "Pro'yu Tanı" ekranı.
///
/// Neden önemli: Kullanıcılar Pro değerini uygulamayı keşfetmeden önce
/// görürse, sonraki paywall karşılaşmalarında "zaten biliyordum" hissiyle
/// daha hızlı karar verirler. Engelleyici değil — "Şimdi değil" ile
/// geçilebilir, ama 7 günlük deneme teklifini burada sunmak dönüşümü
/// belirgin şekilde artırır (sektör ortalaması: soft-paywall sonrası
/// trial başlatma oranı %15-25 civarı).
class WelcomeProScreen extends StatelessWidget {
  const WelcomeProScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final pp = context.watch<PremiumProvider>();
    final l = LangHelper.of(context);

    void goHome() {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    }

    return Scaffold(
      backgroundColor: tp.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),

            // Icon
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFFFFB300).withValues(alpha: 0.4),
                    width: 1.5),
              ),
              child: const Icon(Icons.shield_moon,
                  color: Color(0xFFFFB300), size: 48),
            ),
            const SizedBox(height: 28),

            Text(
              l.t('7 Gün Ücretsiz Dene', 'Try 7 Days Free', '7 Tage Kostenlos Testen'),
              style: TextStyle(
                  color: tp.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l.t(
                'Sığınak Pro\'nun tüm özelliklerini kredi kartı gerekmeden dene. İstediğin zaman iptal et.',
                'Try all Sığınak Pro features without a credit card. Cancel anytime.',
                'Teste alle Sığınak Pro-Funktionen ohne Kreditkarte. Jederzeit kündbar.',
              ),
              style: TextStyle(
                  color: tp.textSecondary, fontSize: 14, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Feature list
            ..._features(l).map((f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    const Icon(Icons.check_circle,
                        color: Color(0xFF43A047), size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(f,
                            style: TextStyle(
                                color: tp.textPrimary, fontSize: 14))),
                  ]),
                )),

            const Spacer(),

            if (pp.errorMessage != null) ...[
              Text(pp.errorMessage!,
                  style: const TextStyle(
                      color: Color(0xFFE53935), fontSize: 12)),
              const SizedBox(height: 10),
            ],

            // Start trial button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () async {
                  await pp.startFreeTrial();
                  if (context.mounted) goHome();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFB300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  l.t('Ücretsiz Denemeyi Başlat', 'Start Free Trial',
                      'Kostenlose Testversion starten'),
                  style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),

            TextButton(
              onPressed: goHome,
              child: Text(
                l.t('Şimdi değil, devam et', 'Not now, continue',
                    'Nicht jetzt, weiter'),
                style: TextStyle(color: tp.textSecondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  List<String> _features(LangHelper l) => [
        l.t('Sınırsız aile üyesi ekleme', 'Unlimited family members',
            'Unbegrenzte Familienmitglieder'),
        l.t('Sınırsız şifreli günlük girişi',
            'Unlimited encrypted journal entries',
            'Unbegrenzte Tagebucheinträge'),
        l.t('Gelişmiş afet protokol paketi',
            'Advanced disaster protocol pack',
            'Erweitertes Katastrophenpaket'),
        l.t('Reklamsız, sınırsız erişim', 'Ad-free, unlimited access',
            'Werbefrei, unbegrenzter Zugang'),
      ];
}
