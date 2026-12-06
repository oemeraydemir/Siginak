import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/locale_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../ble/screens/ble_screen.dart';
import '../breathing/screens/breathing_screen.dart';
import '../checklist/screens/bug_out_bag_screen.dart';
import '../disaster/screens/disaster_screen.dart';
import '../emergency_contacts/screens/emergency_contacts_screen.dart';
import '../family/screens/family_screen.dart';
import '../messages/screens/emergency_messages_screen.dart';
import '../first_aid/screens/first_aid_flow_screen.dart';
import '../guides/screens/visual_guides_screen.dart';
import '../journal/screens/journal_lock_screen.dart';
import '../premium/providers/premium_provider.dart';
import '../quiz/screens/first_aid_quiz_screen.dart';
import '../premium/screens/premium_screen.dart';
import '../premium/widgets/trial_banner.dart';
import '../radio/screens/radio_screen.dart';
import '../repair/screens/repair_guide_screen.dart';
import '../health/screens/health_monitor_screen.dart';
import '../sensors/screens/sensors_screen.dart';
import '../settings/screens/settings_screen.dart';
import '../survival_guide/screens/survival_guide_screen.dart';
import '../tactical/screens/tactical_tools_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lp = context.watch<LocaleProvider>();
    final pp = context.watch<PremiumProvider>();
    final lang = lp.locale.languageCode;
    String t(String tr, String en, String de) =>
        lang == 'tr' ? tr : lang == 'de' ? de : en;

    return Scaffold(
      backgroundColor: tp.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              const SizedBox(height: 22),
              // ── Header ──────────────────────────────────────────────
              Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: tp.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                        color: tp.primary.withValues(alpha: 0.4)),
                  ),
                  child: Icon(Icons.shield, color: tp.primary, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text('Sığınak',
                            style: TextStyle(
                                color: tp.textPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        if (pp.isPro)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB300)
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: const Color(0xFFFFB300)
                                      .withValues(alpha: 0.5)),
                            ),
                            child: const Text('PRO',
                                style: TextStyle(
                                    color: Color(0xFFFFB300),
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold)),
                          ),
                      ]),
                      Text(
                          t(
                              'Taktik Kriz Aracı · v6.0',
                              'Tactical Crisis Tool · v6.0',
                              'Krisentool · v6.0'),
                          style: TextStyle(
                              color: tp.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                // Red-light modu
                GestureDetector(
                  onTap: tp.toggleRedLightMode,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: tp.isRedLightMode
                          ? const Color(0xFFFF1100).withValues(alpha: 0.18)
                          : tp.surface,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                          color: tp.isRedLightMode
                              ? const Color(0xFFFF1100).withValues(alpha: 0.6)
                              : tp.border),
                    ),
                    child: Icon(Icons.remove_red_eye,
                        color: tp.isRedLightMode
                            ? const Color(0xFFFF1100)
                            : tp.textSecondary,
                        size: 19),
                  ),
                ),
                const SizedBox(width: 7),
                // Ayarlar
                GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen())),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: tp.surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: tp.border)),
                    child: Icon(Icons.settings,
                        color: tp.textSecondary, size: 19),
                  ),
                ),
              ]),
              const SizedBox(height: 10),

              // ── Trial countdown ──────────────────────────────────────
              const TrialBanner(),

              // ── Offline chip ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                    color: tp.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: tp.border)),
                child: Row(children: [
                  Icon(Icons.wifi_off, color: tp.accent, size: 13),
                  const SizedBox(width: 7),
                  Expanded(
                      child: Text(
                          t(
                              'Offline çalışır · sıfır zorunlu internet',
                              'Works offline · zero mandatory internet',
                              'Offline · kein Pflicht-Internet'),
                          style: TextStyle(
                              color: tp.textSecondary, fontSize: 11))),
                  if (!pp.isPro) ...[
                    GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PremiumScreen())),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB300)
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                              color: const Color(0xFFFFB300)
                                  .withValues(alpha: 0.5)),
                        ),
                        child: const Text('Pro\'ya Geç',
                            style: TextStyle(
                                color: Color(0xFFFFB300),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 8),

              // ── Kart listesi ─────────────────────────────────────────
              Expanded(
                child: ListView(children: [
                  _card(context, tp, Icons.build,
                      const Color(0xFFFF7043),
                      t('Tamir Rehberi', 'Repair Guide', 'Reparatur-Ratgeber'),
                      t('Araç · Elektrik · Temel tamir — offline',
                          'Vehicle · Electrical · Basic repairs — offline',
                          'Fahrzeug · Elektrik · Grundreparaturen'),
                      badge: t('YENİ', 'NEW', 'NEU'),
                      screen: const RepairGuideScreen()),
                  _card(context, tp, Icons.favorite,
                      const Color(0xFFE91E63),
                      t('Hayati Belirti Rehberi', 'Vital Signs Guide', 'Vitalwerte-Ratgeber'),
                      t('Nabız · Şok · Hipotermi · Kriz protokolleri',
                          'Pulse · Shock · Hypothermia · Crisis protocols',
                          'Puls · Schock · Unterkühlung · Protokolle'),
                      badge: t('YENİ', 'NEW', 'NEU'),
                      screen: const HealthMonitorScreen()),
                  _card(context, tp, Icons.phone_in_talk,
                      const Color(0xFFE53935),
                      t('Acil Numaralar', 'Emergency Numbers', 'Notrufnummern'),
                      t('TR·EU·US acil hatları', 'TR·EU·US emergency lines',
                          'TR·EU·US Notfall'),
                      badge: 'SOS',
                      screen: const EmergencyContactsScreen()),
                  _card(context, tp, Icons.sms,
                      const Color(0xFFFF5252),
                      t('Acil Mesajlar', 'Emergency Messages', 'Notfallnachrichten'),
                      t('Hazır mesaj · iri yazıyla göster · SMS',
                          'Ready messages · show large · SMS',
                          'Fertige Nachrichten · groß zeigen · SMS'),
                      badge: t('YENİ', 'NEW', 'NEU'),
                      screen: const EmergencyMessagesScreen()),
                  _card(context, tp, Icons.medical_services,
                      const Color(0xFFEF5350),
                      t('İlk Yardım', 'First Aid', 'Erste Hilfe'),
                      t('11 acil durum · adım adım · sesli okuma',
                          '11 emergencies · step by step · read aloud',
                          '11 Notfälle · Schritt für Schritt · Vorlesen'),
                      screen: const FirstAidFlowScreen()),
                  _card(context, tp, Icons.quiz,
                      const Color(0xFF7E57C2),
                      t('İlk Yardım Sınavı', 'First Aid Quiz', 'Erste-Hilfe-Quiz'),
                      t('Rastgele sorular · açıklamalı · offline',
                          'Random questions · explained · offline',
                          'Zufallsfragen · mit Erklärung · offline'),
                      badge: t('YENİ', 'NEW', 'NEU'),
                      screen: const FirstAidQuizScreen()),
                  _card(
                      context,
                      tp,
                      Icons.play_circle,
                      const Color(0xFFE91E63),
                      t('Görsel Rehberler', 'Visual Guides',
                          'Visuelle Anleitungen'),
                      t('Turnike·CPR·Heimlich·Atel — adım adım animasyon',
                          'Tourniquet·CPR·Heimlich·Splint — animated steps',
                          'Stauband·CPR·Heimlich — animiert'),
                      badge: t('YENİ', 'NEW', 'NEU'),
                      screen: const VisualGuidesScreen()),
                  _card(
                      context,
                      tp,
                      Icons.terrain,
                      const Color(0xFFFF7043),
                      t('Afet Protokolleri', 'Disaster Protocols',
                          'Katastrophenschutz'),
                      t('Deprem·Sel·Yangın·Çatışma·Kimyasal',
                          'Earthquake·Flood·Fire·Conflict·Chemical',
                          'Erdbeben·Brand·Konflikt'),
                      screen: const DisasterScreen()),
                  _card(
                      context,
                      tp,
                      Icons.people,
                      const Color(0xFF26C6DA),
                      t('Aile Planı', 'Family Plan', 'Familienplan'),
                      t('Üyeler·Buluşma noktaları·Afet planı',
                          'Members·Meeting points·Disaster plan',
                          'Mitglieder·Treffpunkte·Notfallplan'),
                      badge: t('YENİ', 'NEW', 'NEU'),
                      screen: const FamilyScreen()),
                  _card(
                      context,
                      tp,
                      Icons.water_drop,
                      const Color(0xFF1E88E5),
                      t('Hayatta Kalma', 'Survival Guide',
                          'Überlebensratgeber'),
                      t('Su·Barınak·Ateş·Sinyal — offline',
                          'Water·Shelter·Fire·Signaling — offline',
                          'Wasser·Unterkunft·Feuer'),
                      screen: const SurvivalGuideScreen()),
                  _card(
                      context,
                      tp,
                      Icons.backpack,
                      const Color(0xFF43A047),
                      t('Acil Çanta', 'Bug-Out Bag', 'Notfallrucksack'),
                      t('İlerleme takipli hazırlık listesi',
                          'Progress tracked checklist',
                          'Fortschritt-Checkliste'),
                      screen: const BugOutBagScreen()),
                  _card(
                      context,
                      tp,
                      Icons.self_improvement,
                      const Color(0xFF00ACC1),
                      t('Psikolojik Destek', 'Psychological Support',
                          'Psychol. Unterstützung'),
                      t('Box breathing 4-4-4-4 panik kontrolü',
                          'Box breathing 4-4-4-4 panic control',
                          'Box-Atmung 4-4-4-4'),
                      screen: const BreathingScreen()),
                  _card(
                      context,
                      tp,
                      Icons.book,
                      const Color(0xFFFFB300),
                      t('Şifreli Günlük', 'Private Journal',
                          'Verschl. Tagebuch'),
                      t('AES-256 şifreli·PIN korumalı',
                          'AES-256 encrypted·PIN protected',
                          'AES-256 verschlüsselt'),
                      screen: const JournalLockScreen()),
                  _card(
                      context,
                      tp,
                      Icons.build,
                      const Color(0xFF7E57C2),
                      t('Taktik Araçlar', 'Tactical Tools',
                          'Taktische Werkzeuge'),
                      t('Morse SOS·Kırmızı ışık·Turnike zamanlayıcı',
                          'Morse SOS·Red light·Tourniquet timer',
                          'Morse-SOS·Rotlicht·Timer'),
                      screen: const TacticalToolsScreen()),
                  _card(
                      context,
                      tp,
                      Icons.radio,
                      const Color(0xFFFF6F00),
                      t('Radyo & İletişim', 'Radio & Communications',
                          'Radio & Kommunikation'),
                      t('Frekanslar·Online radyo·Telsiz·Morse',
                          'Frequencies·Online radio·Walkie-talkie·Morse',
                          'Frequenzen·Radio·Walkie-Talkie'),
                      screen: const RadioScreen()),
                  _card(
                      context,
                      tp,
                      Icons.explore,
                      const Color(0xFF26A69A),
                      t('Sensörler & Pusula', 'Sensors & Compass',
                          'Sensoren & Kompass'),
                      t('Pusula·İvmeölçer·Darbe ölçer',
                          'Compass·Accelerometer·Impact meter',
                          'Kompass·Beschleunigung·Stoßmesser'),
                      screen: const SensorsScreen()),
                  _card(
                      context,
                      tp,
                      Icons.bluetooth,
                      const Color(0xFF5C6BC0),
                      t('Yakındaki Bluetooth', 'Nearby Bluetooth', 'Bluetooth in der Nähe'),
                      t('Yakındaki cihazları listele', 'List nearby devices',
                          'Geräte in der Nähe auflisten'),
                      screen: const BleScreen()),
                  const SizedBox(height: 14),
                  Center(
                      child: Text(
                          t(
                              'Verilerin cihazında kalır; yalnızca günlük girişleri şifrelenir.',
                              'Your data stays on your device; only journal entries are encrypted.',
                              'Ihre Daten bleiben auf dem Gerät; nur Tagebucheinträge sind verschlüsselt.'),
                          style: TextStyle(
                              color: tp.textSecondary.withValues(alpha: 0.35),
                              fontSize: 11))),
                  const SizedBox(height: 16),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, ThemeProvider tp, IconData icon,
      Color color, String title, String subtitle,
      {String? badge, required Widget screen}) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: tp.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(children: [
          Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 11),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Flexible(
                      child: Text(title,
                          style: TextStyle(
                              color: tp.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold))),
                  if (badge != null) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: color.withValues(alpha: 0.45))),
                      child: Text(badge,
                          style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ]),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                        color: tp.textSecondary,
                        fontSize: 11,
                        height: 1.3)),
              ])),
          Icon(Icons.chevron_right,
              color: color.withValues(alpha: 0.35), size: 16),
        ]),
      ),
    );
  }
}
