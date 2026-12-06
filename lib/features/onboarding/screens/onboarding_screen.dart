import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../premium/screens/welcome_pro_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const _prefKey = 'onboarding_complete';

  static Future<bool> isComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefKey) ?? false;
  }

  static Future<void> markComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, true);
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _ctrl.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await OnboardingScreen.markComplete();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeProScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;

    String t(String tr, String en, String de) =>
        lang == 'tr' ? tr : lang == 'de' ? de : en;

    final pages = [
      _OnboardingPage(
        tp: tp,
        icon: Icons.wifi_off,
        iconColor: const Color(0xFF43A047),
        title: t(
          '100% Çevrimdışı',
          '100% Offline',
          '100% Offline',
        ),
        body: t(
          'Sığınak internet olmadan çalışır. Afet anında baz istasyonları çökse bile tüm verilerine erişirsin.',
          'Sığınak works without internet. Even if cell towers fail during a disaster, all your data stays accessible.',
          'Sığınak funktioniert ohne Internet. Auch wenn Mobilfunkmasten ausfallen, bleiben alle Daten zugänglich.',
        ),
      ),
      _OnboardingPage(
        tp: tp,
        icon: Icons.lock,
        iconColor: const Color(0xFF1E88E5),
        title: t(
          'Güvenli & Şifreli',
          'Secure & Encrypted',
          'Sicher & Verschlüsselt',
        ),
        body: t(
          'Günlük girişlerin AES-256 ile şifrelenir ve PIN\'inle açılır. Diğer verilerin (aile planı, çanta listesi) yalnızca cihazında saklanır, hiçbir sunucuya gönderilmez.',
          'Your journal entries are encrypted with AES-256 and unlocked with your PIN. Your other data (family plan, bag list) stays only on your device and is never sent to a server.',
          'Deine Tagebucheinträge werden mit AES-256 verschlüsselt und mit deiner PIN geöffnet. Deine übrigen Daten (Familienplan, Notfallrucksack) bleiben nur auf deinem Gerät und werden nie an einen Server gesendet.',
        ),
      ),
      _OnboardingPage(
        tp: tp,
        icon: Icons.shield,
        iconColor: const Color(0xFFE53935),
        title: t(
          'Kriz Anında Hazır',
          'Ready for Crisis',
          'Bereit für die Krise',
        ),
        body: t(
          'İlk yardım, afet protokolleri, aile planı, hayatta kalma rehberi — hepsi bir arada, tek ekranda.',
          'First aid, disaster protocols, family plan, survival guide — all in one place, one screen.',
          'Erste Hilfe, Katastrophenpläne, Familienplan, Überlebensführer — alles an einem Ort.',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: tp.background,
      body: SafeArea(
        child: Column(children: [
          // Atla butonu
          Align(
            alignment: Alignment.topRight,
            child: TextButton(
              onPressed: _finish,
              child: Text(
                t('Atla', 'Skip', 'Überspringen'),
                style:
                    TextStyle(color: tp.textSecondary, fontSize: 14),
              ),
            ),
          ),

          // Sayfa içeriği
          Expanded(
            child: PageView(
              controller: _ctrl,
              onPageChanged: (i) => setState(() => _page = i),
              children: pages,
            ),
          ),

          // Noktalar
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                3,
                (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == i ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _page == i
                            ? tp.primary
                            : tp.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
          ),

          const SizedBox(height: 24),

          // İleri / Başla butonu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _next,
                style: ElevatedButton.styleFrom(
                  backgroundColor: tp.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  _page < 2
                      ? t('İleri', 'Next', 'Weiter')
                      : t('Başla', 'Get Started', 'Loslegen'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
        ]),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final ThemeProvider tp;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  const _OnboardingPage({
    required this.tp,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(
                    color: iconColor.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Icon(icon, color: iconColor, size: 56),
            ),
            const SizedBox(height: 36),
            Text(
              title,
              style: TextStyle(
                  color: tp.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              body,
              style: TextStyle(
                  color: tp.textSecondary, fontSize: 15, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}
