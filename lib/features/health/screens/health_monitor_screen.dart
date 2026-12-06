import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';

class HealthMonitorScreen extends StatelessWidget {
  const HealthMonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    String t(String tr, String en, String de) =>
        lang == 'tr' ? tr : lang == 'de' ? de : en;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: tp.background,
        appBar: AppBar(
          title: Text(t('Hayati Belirti Rehberi', 'Vital Signs Guide', 'Vitalwerte-Ratgeber')),
          bottom: TabBar(
            indicatorColor: tp.primary,
            labelColor: tp.primary,
            unselectedLabelColor: tp.textSecondary,
            tabs: [
              Tab(text: t('Hayati', 'Vitals', 'Vital')),
              Tab(text: t('Şok & Acil', 'Shock', 'Schock')),
              Tab(text: t('Çevre', 'Environ.', 'Umwelt')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _VitalsTab(tp: tp, lang: lang, t: t),
            _ShockTab(tp: tp, lang: lang, t: t),
            _EnvironTab(tp: tp, lang: lang, t: t),
          ],
        ),
      ),
    );
  }
}

// ── TAB 1: Hayati Belirtiler ──────────────────────────────────────────────────

class _VitalsTab extends StatefulWidget {
  final ThemeProvider tp;
  final String lang;
  final String Function(String, String, String) t;
  const _VitalsTab({required this.tp, required this.lang, required this.t});

  @override
  State<_VitalsTab> createState() => _VitalsTabState();
}

class _VitalsTabState extends State<_VitalsTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = widget.tp;
    final t = widget.t;
    final lang = widget.lang;

    final vitals = [
      _VitalData(
        name: t('Nabız', 'Heart Rate', 'Herzfrequenz'),
        icon: Icons.favorite,
        color: const Color(0xFFE53935),
        normal: t('60-100/dak', '60-100/min', '60-100/min'),
        low: t('<60 → Bradikardi', '<60 → Bradycardia', '<60 → Bradykardie'),
        high: t('>100 → Taşikardi', '>100 → Tachycardia', '>100 → Tachykardie'),
        critical: t('>150 veya <40 → ACİL', '>150 or <40 → EMERGENCY',
            '>150 oder <40 → NOTFALL'),
        howToMeasure: lang == 'tr'
            ? 'Bilek iç yüzüne iki parmakla bas. 15 saniye say × 4.'
            : lang == 'de'
                ? 'Zwei Finger auf Handgelenkinnenseite drücken. 15 Sek. zählen × 4.'
                : 'Press two fingers on inner wrist. Count for 15 seconds × 4.',
        animate: true,
      ),
      _VitalData(
        name: t('Solunum', 'Breathing', 'Atmung'),
        icon: Icons.air,
        color: const Color(0xFF1E88E5),
        normal: t('12-20/dak', '12-20/min', '12-20/min'),
        low: t('<12 → Solunum yavaş', '<12 → Slow breathing', '<12 → Langsame Atmung'),
        high: t('>25 → Hiperventilasyon', '>25 → Hyperventilation',
            '>25 → Hyperventilation'),
        critical: t('<8 veya durma → ACİL', '<8 or stopped → EMERGENCY',
            '<8 oder gestoppt → NOTFALL'),
        howToMeasure: lang == 'tr'
            ? 'Göğsün yükselip alçalmasını 30 saniye say × 2.'
            : lang == 'de'
                ? 'Heben und Senken der Brust 30 Sek. zählen × 2.'
                : 'Count chest rises for 30 seconds × 2.',
        animate: false,
      ),
      _VitalData(
        name: t('Bilinç Düzeyi', 'Consciousness', 'Bewusstseinslage'),
        icon: Icons.psychology,
        color: const Color(0xFF7E57C2),
        normal: t('AVPU: A (Uyarık)', 'AVPU: A (Alert)', 'AVPU: A (Wach)'),
        low: t('V: Sese yanıt', 'V: Responds to Voice',
            'V: Reagiert auf Stimme'),
        high: t('P: Ağrıya yanıt', 'P: Responds to Pain',
            'P: Reagiert auf Schmerz'),
        critical: t('U: Yanıtsız → ACİL', 'U: Unresponsive → EMERGENCY',
            'U: Reaktionslos → NOTFALL'),
        howToMeasure: lang == 'tr'
            ? 'A=Uyarık, V=Sese yanıt, P=Ağrıya yanıt, U=Yanıtsız.'
            : lang == 'de'
                ? 'A=Wach, V=Auf Stimme, P=Auf Schmerz, U=Keine Reaktion.'
                : 'A=Alert, V=Voice, P=Pain, U=Unresponsive.',
        animate: false,
      ),
      _VitalData(
        name: t('Cilt Rengi & Isısı', 'Skin Color & Temp', 'Hautfarbe & Temperatur'),
        icon: Icons.thermostat,
        color: const Color(0xFFFF7043),
        normal: t('Normal: pembe, ılık, kuru', 'Normal: pink, warm, dry',
            'Normal: rosa, warm, trocken'),
        low: t('Soluk, soğuk → şok riski', 'Pale, cold → shock risk',
            'Blass, kalt → Schockgefahr'),
        high: t('Kızarık, sıcak → ateş/ısı çarpması',
            'Flushed, hot → fever/heat stroke',
            'Gerötet, heiß → Fieber/Hitzschlag'),
        critical: t('Mavi (siyanoz) → ACİL', 'Blue (cyanosis) → EMERGENCY',
            'Blau (Zyanose) → NOTFALL'),
        howToMeasure: lang == 'tr'
            ? 'Alın, boyun ve bilekten renk-ısı-nem değerlendir.'
            : lang == 'de'
                ? 'Stirn, Hals und Handgelenk auf Farbe, Temperatur, Feuchtigkeit prüfen.'
                : 'Assess forehead, neck and wrist for color, temperature, moisture.',
        animate: false,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tp.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tp.border),
          ),
          child: Row(children: [
            Icon(Icons.info_outline, color: tp.textSecondary, size: 16),
            const SizedBox(width: 8),
            Expanded(
                child: Text(
              t(
                'Hayati belirtileri değerlendirmek için AVPU + nabız + solunum kullan.',
                'Use AVPU + pulse + breathing to assess vital signs.',
                'AVPU + Puls + Atmung zur Vitalzeichenbeurteilung nutzen.',
              ),
              style: TextStyle(color: tp.textSecondary, fontSize: 12),
            )),
          ]),
        ),
        const SizedBox(height: 14),
        ...vitals.map((v) => _VitalCard(tp: tp, vital: v, pulseCtrl: _pulse)),
      ],
    );
  }
}

// ── TAB 2: Şok & Acil ────────────────────────────────────────────────────────

class _ShockTab extends StatelessWidget {
  final ThemeProvider tp;
  final String lang;
  final String Function(String, String, String) t;
  const _ShockTab({required this.tp, required this.lang, required this.t});

  @override
  Widget build(BuildContext context) {
    final t = this.t;
    final tp = this.tp;

    final protocols = [
      _HealthProtocol(
        title: t('Şok Tanıma & Müdahale', 'Shock Recognition & Response',
            'Schockerkennung & Reaktion'),
        icon: Icons.warning_amber,
        color: const Color(0xFFE53935),
        sections: [
          _Section(
            heading: t('Belirtiler', 'Symptoms', 'Symptome'),
            content: lang == 'tr'
                ? '• Hızlı, zayıf nabız (>100/dak)\n• Soluk, nemli, soğuk cilt\n• Hızlı, sığ solunum\n• Bilinç bulanıklığı, ajitasyon\n• Bulantı, susuzluk\n• Düşük idrar çıkışı'
                : lang == 'de'
                    ? '• Schneller, schwacher Puls (>100/min)\n• Blasse, feuchte, kalte Haut\n• Schnelle, flache Atmung\n• Verwirrtheit, Unruhe\n• Übelkeit, Durst\n• Wenig Urinausscheidung'
                    : '• Rapid, weak pulse (>100/min)\n• Pale, clammy, cold skin\n• Rapid, shallow breathing\n• Confusion, agitation\n• Nausea, thirst\n• Low urine output',
          ),
          _Section(
            heading: t('Müdahale', 'Response', 'Maßnahmen'),
            content: lang == 'tr'
                ? '1. 112\'yi ara — acil tıbbi yardım iste\n2. Kişiyi yatır, bacakları 30 cm yükselt (kafa/göğüs yaralanması yoksa)\n3. Sıcak tut — battaniye veya giysi\n4. Ağızdan yiyecek/içecek verme\n5. Kanama varsa dur — turnike veya baskı\n6. Solunum takibi yap\n7. Şok pozisyonunu koru ta yardım gelene kadar'
                : lang == 'de'
                    ? '1. 112 anrufen — sofortige Hilfe anfordern\n2. Person hinlegen, Beine 30 cm hochlagern (kein Kopf-/Brusttrauma)\n3. Warm halten — Decke oder Kleidung\n4. Nichts zu essen/trinken geben\n5. Blutungen stoppen — Stauband oder Druck\n6. Atmung überwachen\n7. Schocklagerung bis Hilfe eintrifft'
                    : '1. Call 112 — request immediate help\n2. Lay person down, elevate legs 30 cm (no head/chest injury)\n3. Keep warm — blanket or clothing\n4. Do not give food or drink\n5. Stop bleeding — tourniquet or pressure\n6. Monitor breathing\n7. Maintain shock position until help arrives',
          ),
        ],
      ),
      _HealthProtocol(
        title: t('Anafilaksi (Şiddetli Alerji)', 'Anaphylaxis (Severe Allergy)',
            'Anaphylaxie (schwere Allergie)'),
        icon: Icons.emergency,
        color: const Color(0xFFE91E63),
        sections: [
          _Section(
            heading: t('Acil Belirtiler', 'Emergency Symptoms', 'Notfallsymptome'),
            content: lang == 'tr'
                ? '• Nefes darlığı, hırıltı\n• Yüz, dudak veya boğaz şişmesi\n• Döküntü ve kaşıntı\n• Hızlı nabız, kan basıncı düşüşü\n• Baş dönmesi, bilinç kaybı'
                : lang == 'de'
                    ? '• Atemnot, Keuchen\n• Schwellung im Gesicht, Lippen, Kehle\n• Ausschlag und Juckreiz\n• Schneller Puls, Blutdruckabfall\n• Schwindel, Bewusstlosigkeit'
                    : '• Difficulty breathing, wheezing\n• Swelling of face, lips, or throat\n• Rash and itching\n• Rapid pulse, blood pressure drop\n• Dizziness, loss of consciousness',
          ),
          _Section(
            heading: t('Müdahale', 'Response', 'Maßnahmen'),
            content: lang == 'tr'
                ? '1. EpiPen (adrenalin) varsa hemen uygula — dış uyluk\n2. 112\'yi ara\n3. Kişiyi yatır, bacakları kaldır (nefes alamıyorsa otur)\n4. İkinci doz EpiPen 5-15 dakika sonra\n5. Aspirin VERME\n6. Hastaneye gidinceye kadar izle'
                : lang == 'de'
                    ? '1. EpiPen (Adrenalin) sofort anwenden — Oberschenkelaußenseite\n2. 112 anrufen\n3. Person hinlegen, Beine hochlagern (bei Atemnot: sitzen)\n4. Zweite EpiPen-Dosis nach 5-15 Minuten\n5. Kein Aspirin geben\n6. Bis ins Krankenhaus überwachen'
                    : '1. Administer EpiPen immediately — outer thigh\n2. Call 112\n3. Lay person down, raise legs (if breathing difficulty: sit up)\n4. Second EpiPen dose after 5-15 minutes\n5. Do NOT give aspirin\n6. Monitor until hospital',
          ),
        ],
      ),
      _HealthProtocol(
        title: t('Diyabet Acili', 'Diabetic Emergency', 'Diabetischer Notfall'),
        icon: Icons.bloodtype,
        color: const Color(0xFFFF7043),
        sections: [
          _Section(
            heading: t('Hipoglisemi (Düşük Şeker)', 'Hypoglycemia (Low Sugar)',
                'Hypoglykämie (Niedriger Zucker)'),
            content: lang == 'tr'
                ? 'Belirtiler: Titreme, terleme, baş dönmesi, konfüzyon.\nBilinçliyse: Şeker, meyve suyu veya tatlı içecek ver.\nBilinçsizse: Ağızdan bir şey verme — 112\'yi ara.'
                : lang == 'de'
                    ? 'Symptome: Zittern, Schwitzen, Schwindel, Verwirrtheit.\nBei Bewusstsein: Zucker, Fruchtsaft oder Süßgetränk geben.\nBewusstlos: Nichts oral geben — 112 anrufen.'
                    : 'Symptoms: Trembling, sweating, dizziness, confusion.\nConscious: Give sugar, juice, or sweet drink.\nUnconscious: Nothing by mouth — call 112.',
          ),
          _Section(
            heading: t('Hiperglisemi (Yüksek Şeker)', 'Hyperglycemia (High Sugar)',
                'Hyperglykämie (Hoher Zucker)'),
            content: lang == 'tr'
                ? 'Belirtiler: Aşırı susuzluk, sık idrara çıkma, meyve kokusu ağızdan, bulanık görme.\nYavaş gelişir — tıbbi yardım gerektirir.\nBilinci yerindeyse bol su iç.'
                : lang == 'de'
                    ? 'Symptome: Starker Durst, häufiges Wasserlassen, Obstgeruch im Atem, verschwommenes Sehen.\nEntwickelt sich langsam — medizinische Hilfe erforderlich.\nBei Bewusstsein: viel Wasser trinken.'
                    : 'Symptoms: Extreme thirst, frequent urination, fruity breath smell, blurred vision.\nDevelops slowly — requires medical care.\nIf conscious: drink plenty of water.',
          ),
        ],
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...protocols
            .map((p) => _ProtocolCard(tp: tp, protocol: p)),
      ],
    );
  }
}

// ── TAB 3: Çevre Kaynaklı ────────────────────────────────────────────────────

class _EnvironTab extends StatelessWidget {
  final ThemeProvider tp;
  final String lang;
  final String Function(String, String, String) t;
  const _EnvironTab({required this.tp, required this.lang, required this.t});

  @override
  Widget build(BuildContext context) {
    final t = this.t;
    final tp = this.tp;

    final protocols = [
      _HealthProtocol(
        title: t('Hipotermi (Donma)', 'Hypothermia', 'Unterkühlung'),
        icon: Icons.ac_unit,
        color: const Color(0xFF1E88E5),
        sections: [
          _Section(
            heading: t('Evreler', 'Stages', 'Stadien'),
            content: lang == 'tr'
                ? '🟡 Hafif (32-35°C): Titreme, deri karıncalanması\n🟠 Orta (28-32°C): Titreme durur, uyuşukluk, koordinasyon kaybı\n🔴 Şiddetli (<28°C): Bilinç kaybı, solunum yavaşlar'
                : lang == 'de'
                    ? '🟡 Leicht (32-35°C): Zittern, Kribbeln der Haut\n🟠 Mittel (28-32°C): Zittern hört auf, Schläfrigkeit, Koordinationsverlust\n🔴 Schwer (<28°C): Bewusstlosigkeit, Atmung verlangsamt'
                    : '🟡 Mild (32-35°C): Shivering, skin tingling\n🟠 Moderate (28-32°C): Shivering stops, drowsiness, coordination loss\n🔴 Severe (<28°C): Loss of consciousness, breathing slows',
          ),
          _Section(
            heading: t('Müdahale', 'Response', 'Maßnahmen'),
            content: lang == 'tr'
                ? '1. Islak kıyafetleri çıkar\n2. Kuru, rüzgar almayan bir yere taşı\n3. Battaniyeyle sar (alüminyum örtü idealdir)\n4. Koltuk altı, kasık ve boyna ılık kompres\n5. Bilinci yerindeyse ılık (sıcak değil!) içecek ver\n6. Kollar ve bacakları ovma — tehlikeli!\n7. 112\'yi ara — tüm hipotermiler tıbbi değerlendirme gerektirir'
                : lang == 'de'
                    ? '1. Nasse Kleidung entfernen\n2. An windgeschützten Ort bringen\n3. In Decke wickeln (Rettungsdecke ideal)\n4. Warme Kompressen an Achseln, Leiste und Hals\n5. Bei Bewusstsein: lauwarmes (nicht heißes!) Getränk\n6. NICHT die Arme und Beine reiben — gefährlich!\n7. 112 anrufen — alle Hypothermien brauchen medizinische Versorgung'
                    : '1. Remove wet clothing\n2. Move to wind-sheltered location\n3. Wrap in blanket (thermal rescue blanket is ideal)\n4. Warm compress to armpits, groin, and neck\n5. If conscious: warm (not hot!) drink\n6. Do NOT rub arms and legs — dangerous!\n7. Call 112 — all hypothermia cases need medical evaluation',
          ),
        ],
      ),
      _HealthProtocol(
        title: t('Isı Çarpması & Bitkinliği', 'Heat Stroke & Exhaustion',
            'Hitzschlag & Erschöpfung'),
        icon: Icons.wb_sunny,
        color: const Color(0xFFFF7043),
        sections: [
          _Section(
            heading:
                t('Isı Yorgunluğu vs Isı Çarpması', 'Heat Exhaustion vs Heat Stroke',
                    'Hitzeerschöpfung vs Hitzschlag'),
            content: lang == 'tr'
                ? '🟡 Isı Yorgunluğu:\n• Terleme, baş dönmesi, bulantı\n• Deri serin ve nemli\n• Bilinç açık\n\n🔴 Isı Çarpması (ACİL!):\n• Deri kuru ve sıcak\n• Vücut sıcaklığı >40°C\n• Bilinç bozukluğu veya kaybı'
                : lang == 'de'
                    ? '🟡 Hitzeerschöpfung:\n• Schwitzen, Schwindel, Übelkeit\n• Haut kühl und feucht\n• Bewusstsein klar\n\n🔴 Hitzschlag (NOTFALL!):\n• Haut trocken und heiß\n• Körpertemperatur >40°C\n• Bewusstseinsstörung oder -verlust'
                    : '🟡 Heat Exhaustion:\n• Sweating, dizziness, nausea\n• Skin cool and moist\n• Consciousness clear\n\n🔴 Heat Stroke (EMERGENCY!):\n• Skin dry and hot\n• Body temperature >40°C\n• Confusion or loss of consciousness',
          ),
          _Section(
            heading: t('Müdahale', 'Response', 'Maßnahmen'),
            content: lang == 'tr'
                ? '1. Serin, gölge bir yere taşı\n2. Fazla kıyafeti çıkar\n3. Boyun, koltuk altı ve kasığa soğuk kompres\n4. Bilinci yerindeyse soğuk su iç (çok değil)\n5. Islak bez veya soğuk su püskürterek soğut\n6. Isı çarpmasında 112\'yi ara — hayati risk'
                : lang == 'de'
                    ? '1. An kühlen, schattigen Ort bringen\n2. Überschüssige Kleidung entfernen\n3. Kalte Kompressen an Hals, Achseln und Leiste\n4. Bei Bewusstsein: kaltes Wasser trinken (nicht zu viel)\n5. Mit feuchtem Tuch oder kaltem Wasser kühlen\n6. Bei Hitzschlag 112 anrufen — Lebensgefahr'
                    : '1. Move to cool, shaded location\n2. Remove excess clothing\n3. Cold compresses to neck, armpits, groin\n4. If conscious: drink cold water (not too much)\n5. Cool with wet cloth or cold water spray\n6. Heat stroke: call 112 — life-threatening',
          ),
        ],
      ),
      _HealthProtocol(
        title: t('CO Zehirlenmesi', 'CO Poisoning', 'CO-Vergiftung'),
        icon: Icons.masks,
        color: const Color(0xFF7E57C2),
        sections: [
          _Section(
            heading: t('Tehlike', 'Danger', 'Gefahr'),
            content: lang == 'tr'
                ? '⚠️ CO renksiz, kokusuz, tatsız bir gazdır.\nBelirtiler: Baş ağrısı, bulantı, baş dönmesi, bilinç kaybı.\nKaynaklar: Jeneratör, soba, araç egzozu kapalı alanda.'
                : lang == 'de'
                    ? '⚠️ CO ist farb-, geruch- und geschmacklos.\nSymptome: Kopfschmerzen, Übelkeit, Schwindel, Bewusstlosigkeit.\nQuellen: Generator, Ofen, Fahrzeugauspuff in geschlossenen Räumen.'
                    : '⚠️ CO is colorless, odorless, and tasteless.\nSymptoms: Headache, nausea, dizziness, loss of consciousness.\nSources: Generator, stove, vehicle exhaust in enclosed spaces.',
          ),
          _Section(
            heading: t('Acil Müdahale', 'Emergency Response', 'Notfallreaktion'),
            content: lang == 'tr'
                ? '1. 🚨 Hemen ortamdan çık — güvenli bir yere git\n2. Kapı ve pencereleri aç — havalandır\n3. Kaynağı kapat (jeneratör, soba)\n4. 112\'yi ara\n5. Etkilenen kişi bilinçsizse CPR başlat\n6. Oksijen tedavisi için hastaneye git\n7. ⚠️ Kurtarmak için içeri girme — sen de etkilenirsin'
                : lang == 'de'
                    ? '1. 🚨 Sofort Bereich verlassen — ins Freie\n2. Türen und Fenster öffnen — lüften\n3. Quelle abstellen (Generator, Ofen)\n4. 112 anrufen\n5. Bewusstlose Person: CPR beginnen\n6. Für Sauerstofftherapie ins Krankenhaus\n7. ⚠️ Nicht zur Rettung hineingehen — eigene Gefährdung!'
                    : '1. 🚨 Exit area immediately — get to fresh air\n2. Open doors and windows — ventilate\n3. Shut off source (generator, stove)\n4. Call 112\n5. Unconscious person: start CPR\n6. Go to hospital for oxygen therapy\n7. ⚠️ Do NOT enter to rescue — you will be affected too',
          ),
        ],
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...protocols.map((p) => _ProtocolCard(tp: tp, protocol: p)),
      ],
    );
  }
}

// ── Data models ───────────────────────────────────────────────────────────────

class _VitalData {
  final String name, normal, low, high, critical, howToMeasure;
  final IconData icon;
  final Color color;
  final bool animate;
  const _VitalData({
    required this.name,
    required this.icon,
    required this.color,
    required this.normal,
    required this.low,
    required this.high,
    required this.critical,
    required this.howToMeasure,
    required this.animate,
  });
}

class _HealthProtocol {
  final String title;
  final IconData icon;
  final Color color;
  final List<_Section> sections;
  const _HealthProtocol(
      {required this.title,
      required this.icon,
      required this.color,
      required this.sections});
}

class _Section {
  final String heading, content;
  const _Section({required this.heading, required this.content});
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _VitalCard extends StatefulWidget {
  final ThemeProvider tp;
  final _VitalData vital;
  final AnimationController pulseCtrl;
  const _VitalCard(
      {required this.tp, required this.vital, required this.pulseCtrl});

  @override
  State<_VitalCard> createState() => _VitalCardState();
}

class _VitalCardState extends State<_VitalCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tp = widget.tp;
    final v = widget.vital;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: v.color.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              // Animated heart icon for pulse
              AnimatedBuilder(
                animation: widget.pulseCtrl,
                builder: (_, __) {
                  final scale = v.animate
                      ? 1.0 + widget.pulseCtrl.value * 0.25
                      : 1.0;
                  return Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: v.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12)),
                    child: Transform.scale(
                      scale: scale,
                      child: Icon(v.icon, color: v.color, size: 22),
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                Text(v.name,
                    style: TextStyle(
                        color: tp.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(v.normal,
                    style: TextStyle(
                        color: const Color(0xFF43A047), fontSize: 12)),
              ])),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                  color: v.color, size: 20),
            ]),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(children: [
              _ValueRow(color: const Color(0xFF43A047), label: '✓ Normal', value: v.normal),
              _ValueRow(color: const Color(0xFFFFB300), label: '▼ Düşük', value: v.low),
              _ValueRow(color: const Color(0xFFFF7043), label: '▲ Yüksek', value: v.high),
              _ValueRow(color: const Color(0xFFE53935), label: '🚨 Kritik', value: v.critical),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: v.color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: v.color.withValues(alpha: 0.2)),
                ),
                child: Row(children: [
                  Icon(Icons.touch_app, color: v.color, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(v.howToMeasure,
                          style: TextStyle(
                              color: tp.textSecondary,
                              fontSize: 12,
                              height: 1.4))),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final Color color;
  final String label, value;
  const _ValueRow(
      {required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: TextStyle(
                      color: color, fontSize: 11, fontWeight: FontWeight.bold))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(color: Colors.white70, fontSize: 12))),
        ]),
      );
}

class _ProtocolCard extends StatefulWidget {
  final ThemeProvider tp;
  final _HealthProtocol protocol;
  const _ProtocolCard({required this.tp, required this.protocol});

  @override
  State<_ProtocolCard> createState() => _ProtocolCardState();
}

class _ProtocolCardState extends State<_ProtocolCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tp = widget.tp;
    final p = widget.protocol;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.color.withValues(alpha: 0.35)),
      ),
      child: Column(children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: p.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(p.icon, color: p.color, size: 22)),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(p.title,
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold))),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                  color: p.color, size: 20),
            ]),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: p.sections
                    .map((s) => _SectionWidget(tp: tp, section: s, color: p.color))
                    .toList()),
          ),
      ]),
    );
  }
}

class _SectionWidget extends StatelessWidget {
  final ThemeProvider tp;
  final _Section section;
  final Color color;
  const _SectionWidget(
      {required this.tp, required this.section, required this.color});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(section.heading,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Text(section.content,
                style: TextStyle(
                    color: tp.textPrimary, fontSize: 13, height: 1.55)),
          ),
        ],
      );
}
