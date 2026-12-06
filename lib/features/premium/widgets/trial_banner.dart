import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../core/utils/lang_helper.dart';
import '../providers/premium_provider.dart';
import '../screens/premium_screen.dart';

/// Aktif deneme süresi varken ana ekranda gösterilen geri sayım banner'ı.
///
/// Neden önemli: Süre kısıtı somut hale geldiğinde ("3 gün kaldı") kullanıcı
/// kayıp korkusuyla (loss aversion) satın alma kararını erteleme eğilimini
/// azaltır. Sektörde bu tip banner'lar deneme→ücretli dönüşümünü belirgin
/// artırır.
class TrialBanner extends StatelessWidget {
  const TrialBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final pp = context.watch<PremiumProvider>();
    final l = LangHelper.of(context);

    if (!pp.isInTrial) return const SizedBox.shrink();

    final days = pp.trialDaysRemaining;
    final urgent = days <= 2;
    final color = urgent ? const Color(0xFFE53935) : const Color(0xFFFFB300);

    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const PremiumScreen())),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(children: [
          Icon(urgent ? Icons.timer : Icons.shield_moon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              days > 0
                  ? l.t(
                      'Pro deneme süren: $days gün kaldı',
                      'Trial ends in $days days',
                      'Testversion endet in $days Tagen',
                    )
                  : l.t(
                      'Pro deneme süren bugün doluyor',
                      'Trial ends today',
                      'Testversion endet heute',
                    ),
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          Text(l.t('Devam Et →', 'Continue →', 'Weiter →'),
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
