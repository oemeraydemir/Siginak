import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../core/utils/lang_helper.dart';

class RepairGuideScreen extends StatelessWidget {
  const RepairGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final l = LangHelper.of(context);
    final categories = _buildCategories(l);

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(l.t('Tamir Rehberi', 'Repair Guide', 'Reparatur-Ratgeber')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoBanner(
            tp: tp,
            icon: Icons.build,
            color: const Color(0xFFFF7043),
            text: l.t(
              'Araç arızası, elektrik kesintisi veya temel tamir durumları için offline rehber.',
              'Offline guide for vehicle breakdowns, power failures, or basic repairs.',
              'Offline-Leitfaden für Fahrzeugpannen, Stromausfälle und Grundreparaturen.',
            ),
          ),
          const SizedBox(height: 16),
          ...categories.map((cat) => _CategorySection(tp: tp, cat: cat, l: l)),
        ],
      ),
    );
  }

  List<_RepairCategory> _buildCategories(LangHelper l) {
    return [
      // ── ARAÇ ARIZALARI ─────────────────────────────────────────────────────
      _RepairCategory(
        title: l.t('🚗 Araç Arızaları', '🚗 Vehicle Failures', '🚗 Fahrzeugprobleme'),
        color: const Color(0xFFE53935),
        items: [
          _RepairItem(
            title: l.t('Lastik Patlaması', 'Flat Tire', 'Reifenpanne'),
            icon: Icons.trip_origin,
            urgency: _Urgency.high,
            diagramType: _DiagramType.flatTire,
            steps: l.isTr
                ? [
                    '⚠️ Paniklemeden direksiyonu sıkıca tut',
                    'Aracı yavaşça yavaşlat — ani fren yapma!',
                    'Güvenli bir yere çek, motoru kapat',
                    'Dörtlü uyarı flaşörlerini aç',
                    'Stepne, kriko ve bijon anahtarını çıkar',
                    'Aracı düz ve sağlam zemine aldığını doğrula',
                    'Patlak lastiğin karşı köşesine takoz koy',
                    'Bijonları önce gevşet (henüz çıkarma)',
                    'Eşik altındaki jack noktasına krikoyu yerleştir',
                    'Aracı tekerlek yerden kalkana kadar kaldır',
                    'Bijonları çıkar — çapraz sırayla yenisini tak',
                    'Stepneyi tak, bijonları elle sıkıştır',
                    'Aracı indir, bijonları çapraz olarak tam sık',
                    'Max hız: stepne ile 80 km/h — hemen tamire git',
                  ]
                : l.isDe
                    ? [
                        '⚠️ Ruhig bleiben, Lenkrad fest halten',
                        'Fahrzeug langsam verzögern — nicht hart bremsen!',
                        'Sicher anhalten, Motor aus',
                        'Warnblinker einschalten',
                        'Ersatzreifen, Wagenheber und Radschlüssel holen',
                        'Fahrzeug auf ebenem, festem Untergrund',
                        'Keil an gegenüberliegendem Rad anbringen',
                        'Radmuttern zunächst nur lockern',
                        'Wagenheber an Aufnahmepunkt positionieren',
                        'Fahrzeug anheben bis Rad den Boden verlässt',
                        'Radmuttern entfernen — neuen Reifen kreuzweise montieren',
                        'Rad aufsetzen, Muttern handfest anziehen',
                        'Fahrzeug absenken, Muttern über Kreuz festziehen',
                        'Max. 80 km/h mit Reservereifen',
                      ]
                    : [
                        '⚠️ Stay calm — grip steering wheel firmly',
                        'Decelerate gradually — do NOT brake hard!',
                        'Pull over safely, turn off engine',
                        'Turn on hazard lights',
                        'Get spare tire, jack, and lug wrench',
                        'Ensure vehicle is on flat, solid ground',
                        'Place wedge against opposite wheel',
                        'Loosen lug nuts first (don\'t remove yet)',
                        'Position jack under designated jack point',
                        'Raise vehicle until flat tire clears ground',
                        'Remove lug nuts — mount spare diagonally',
                        'Hand-tighten all lug nuts',
                        'Lower vehicle, torque lug nuts in star pattern',
                        'Max 80 km/h on spare — get repair immediately',
                      ],
          ),
          _RepairItem(
            title: l.t('Akü Boşaldı', 'Dead Battery', 'Leere Batterie'),
            icon: Icons.battery_0_bar,
            urgency: _Urgency.medium,
            diagramType: _DiagramType.battery,
            steps: l.isTr
                ? [
                    'İki araç yan yana getir veya takviyelik akü bul',
                    'Her iki araç da kapalı olsun',
                    'Kırmızı kablo: boş aküye (+) → takviye aküye (+)',
                    'Siyah kablo: takviye aküye (-) → boş aracın motor bloğuna',
                    'Takviye aracı çalıştır, 2-3 dakika bekle',
                    'Arızalı aracı çalıştırmayı dene',
                    'Başarılı olursa kabloları ters sırayla söküm',
                    'En az 20 dakika sürüş yaparak aküyü şarj et',
                    'Sorun tekrarlarsa akü veya alternatör arızalı',
                  ]
                : l.isDe
                    ? [
                        'Zwei Fahrzeuge nebeneinander oder Starthilfe-Akku',
                        'Beide Fahrzeuge ausschalten',
                        'Rotes Kabel: leere Batterie (+) → Spender (+)',
                        'Schwarzes Kabel: Spender (-) → Motorblock',
                        'Spenderfahrzeug starten, 2-3 Minuten warten',
                        'Pannenfahrzeug starten',
                        'Bei Erfolg: Kabel in umgekehrter Reihenfolge lösen',
                        'Mindestens 20 Minuten fahren zum Laden',
                        'Bei Wiederholung: Batterie oder Lichtmaschine defekt',
                      ]
                    : [
                        'Get another vehicle alongside or a jump starter pack',
                        'Both vehicles OFF',
                        'Red cable: dead battery (+) → donor battery (+)',
                        'Black cable: donor battery (-) → engine block',
                        'Start donor vehicle, wait 2-3 minutes',
                        'Attempt to start dead vehicle',
                        'If successful: remove cables in reverse order',
                        'Drive at least 20 minutes to recharge',
                        'If problem recurs: battery or alternator faulty',
                      ],
          ),
          _RepairItem(
            title:
                l.t('Motor Aşırı Isındı', 'Engine Overheating', 'Motor überhitzt'),
            icon: Icons.thermostat,
            urgency: _Urgency.critical,
            diagramType: _DiagramType.overheat,
            steps: l.isTr
                ? [
                    '🔴 Hemen dur — motoru KAPAT!',
                    'Kaputu açma — en az 30 dakika bekle',
                    'Radyatör kapağına kesinlikle dokunma (buhar basmaca riski)',
                    'Soğuduktan sonra radyatör suyunu kontrol et',
                    'Su yoksa temiz su ekle (acil durum)',
                    'Su sızıntısı, yanmış koku veya beyaz duman → çekici çağır',
                    'Motor yağını kontrol et',
                    'Her 10 km\'de sıcaklık göstergesini takip et',
                  ]
                : l.isDe
                    ? [
                        '🔴 Sofort anhalten — Motor AUSSCHALTEN!',
                        'Haube NICHT öffnen — mindestens 30 Minuten warten',
                        'Kühlerverschlussdeckel NICHT anfassen',
                        'Nach Abkühlung Kühlwasserstand prüfen',
                        'Bei Mangel sauberes Wasser nachfüllen',
                        'Wasseraustritt, Brandgeruch → Abschleppen',
                        'Motoröl prüfen',
                        'Alle 10 km Temperaturanzeige überwachen',
                      ]
                    : [
                        '🔴 Stop immediately — TURN OFF engine!',
                        'Do NOT open hood — wait at least 30 minutes',
                        'Do NOT touch radiator cap (steam burn risk)',
                        'After cooling, check coolant level',
                        'If empty, add clean water (emergency only)',
                        'Water leak or white smoke → call tow truck',
                        'Check engine oil level',
                        'Monitor temperature gauge every 10 km',
                      ],
          ),
          _RepairItem(
            title: l.t('Yakıt Bitti', 'Out of Fuel', 'Kein Kraftstoff'),
            icon: Icons.local_gas_station,
            urgency: _Urgency.medium,
            diagramType: _DiagramType.none,
            steps: l.isTr
                ? [
                    'Yolu terk et — acil şerite çek, dörtlü aç',
                    'Gerekirse iterek güvenli yere al',
                    'Güvenlik mesafesi koy — reflektör veya taş',
                    'Yakın istasyonu bul (offline harita veya bellek)',
                    'Yardım iste veya bidon temin et',
                    'Yakıt eklerken sigarayı söndür',
                    'Dizel araca benzin girdi mi? Çalıştırma — motor zarar görür!',
                  ]
                : l.isDe
                    ? [
                        'Fahrstreifen verlassen — Warnblinker an',
                        'Falls nötig: schieben bis zum sicheren Ort',
                        'Sicherheitsabstand: Warndreieck oder Steine',
                        'Nächste Tankstelle finden',
                        'Hilfe anfordern oder Kanister besorgen',
                        'Beim Betanken: nicht rauchen',
                        'Falscher Kraftstoff → NICHT starten!',
                      ]
                    : [
                        'Exit road — pull onto shoulder, hazards on',
                        'Push to safe location if needed',
                        'Set safety perimeter — triangle or rocks',
                        'Find nearest station (offline map or memory)',
                        'Request help or find a fuel container',
                        'No smoking while refueling',
                        'Wrong fuel type? Do NOT start — engine damage!',
                      ],
          ),
        ],
      ),

      // ── ELEKTRİK ───────────────────────────────────────────────────────────
      _RepairCategory(
        title: l.t('⚡ Elektrik & Elektronik', '⚡ Electrical & Electronics',
            '⚡ Elektrik & Elektronik'),
        color: const Color(0xFFFFB300),
        items: [
          _RepairItem(
            title: l.t('Sigorta Attı', 'Blown Fuse', 'Sicherung defekt'),
            icon: Icons.electrical_services,
            urgency: _Urgency.medium,
            diagramType: _DiagramType.fuse,
            steps: l.isTr
                ? [
                    'Ana şalteri kapat — güvenlik birinci',
                    'Sigorta kutusunu bul (dağıtım panosunda)',
                    'Hangi devrenin atmış olduğunu belirle',
                    'Atmış sigorta görsel olarak farklı görünür (tel kopuk)',
                    'Multimetre ile test et: 0 = atmış',
                    'Aynı amper değerinde sigorta tak',
                    'Şalteri aç, devreyi test et',
                    'Sigorta tekrar atıyorsa aşırı yük veya kısa devre var',
                    'Kısa devre şüphesinde elektrikçi çağır',
                  ]
                : l.isDe
                    ? [
                        'Hauptschalter ausschalten — Sicherheit zuerst',
                        'Sicherungskasten finden',
                        'Defekte Sicherung identifizieren',
                        'Durchgebrannte Sicherung visuell erkennen',
                        'Mit Multimeter prüfen: 0 = defekt',
                        'Sicherung mit gleichem Ampere-Wert einsetzen',
                        'Schalter einschalten, Stromkreis testen',
                        'Sicherung fliegt erneut? Überlastung oder Kurzschluss',
                        'Bei Kurzschlussverdacht: Elektriker rufen',
                      ]
                    : [
                        'Turn off main switch — safety first',
                        'Locate the fuse box (distribution panel)',
                        'Identify which circuit has blown',
                        'Blown fuse is visually distinct (broken wire inside)',
                        'Test with multimeter: reads 0 = blown',
                        'Replace with same amperage fuse',
                        'Turn on switch, test the circuit',
                        'Fuse blows again? Overload or short circuit',
                        'Suspected short circuit: call an electrician',
                      ],
          ),
          _RepairItem(
            title: l.t('Jeneratör Kurulumu', 'Generator Setup', 'Generatorbetrieb'),
            icon: Icons.power,
            urgency: _Urgency.high,
            diagramType: _DiagramType.generator,
            steps: l.isTr
                ? [
                    '⚠️ Jeneratörü asla kapalı alanda çalıştırma — CO zehirlenmesi!',
                    'Açık alanda, binadan en az 5 metre uzakta kur',
                    'Egzoz yönüne dikkat et — kapı/pencereden uzak olsun',
                    'Yakıtı doldur (soğuk motorla)',
                    'Hava filtresini kontrol et',
                    'Yağ seviyesini kontrol et',
                    'Choke\'u kapat (soğuk başlatma için)',
                    'Yakıt vanasını aç',
                    'Starter ipini çek veya elektrikli başlatıcıyı kullan',
                    'Motor ısındıktan sonra choke\'u aç',
                    'Cihazları bağla — toplam watt kapasiteyi aşma',
                  ]
                : l.isDe
                    ? [
                        '⚠️ NIEMALS in geschlossenen Räumen betreiben — CO!',
                        'Im Freien, mindestens 5 Meter vom Gebäude',
                        'Abgasrichtung von Türen/Fenstern weg',
                        'Kraftstoff einfüllen (kalter Motor)',
                        'Luftfilter prüfen',
                        'Ölstand prüfen',
                        'Choke schließen (Kaltstart)',
                        'Kraftstoffhahn öffnen',
                        'Starterseil ziehen oder E-Starter benutzen',
                        'Nach Erwärmen Choke öffnen',
                        'Geräte anschließen — Gesamtwatt nicht überschreiten',
                      ]
                    : [
                        '⚠️ NEVER run indoors — carbon monoxide poisoning!',
                        'Outdoors only, at least 5 meters from any building',
                        'Point exhaust away from doors and windows',
                        'Fill fuel (cold engine)',
                        'Check air filter',
                        'Check oil level',
                        'Close choke (cold start)',
                        'Open fuel valve',
                        'Pull starter cord or use electric starter',
                        'After warm-up, open choke',
                        'Connect devices — don\'t exceed total watt capacity',
                      ],
          ),
          _RepairItem(
            title:
                l.t('Güneş Paneli + Akü', 'Solar Panel + Battery', 'Solaranlage + Akku'),
            icon: Icons.solar_power,
            urgency: _Urgency.low,
            diagramType: _DiagramType.none,
            steps: l.isTr
                ? [
                    'Panel güneye bak, 30-45° açıyla eğil',
                    'Gölgeden uzak tut — kısmi gölge bile verimi %50 düşürür',
                    'Şarj kontrol cihazını (MPPT/PWM) panele bağla',
                    'Kontrol cihazını aküye bağla (+, sonra -)',
                    'Akü doluluk göstergesini kontrol et',
                    'Yük çıkışına cihazları bağla',
                    '12V sistem: LED aydınlatma, telefon şarj, küçük pompa',
                  ]
                : l.isDe
                    ? [
                        'Panel nach Süden ausrichten, 30-45° Neigung',
                        'Schatten vermeiden',
                        'Laderegler (MPPT/PWM) an Panel anschließen',
                        'Laderegler an Batterie anschließen (+, dann -)',
                        'Ladestandsanzeige prüfen',
                        'Geräte an Lastausgang anschließen',
                        '12V-System: LED, Handyladen, Kleinpumpe',
                      ]
                    : [
                        'Face panel south, tilt 30-45 degrees',
                        'Avoid shade — partial shade halves output',
                        'Connect charge controller (MPPT/PWM) to panel',
                        'Connect controller to battery (+, then -)',
                        'Check battery level indicator',
                        'Connect devices to load output',
                        '12V system: LED lights, phone charging, small pump',
                      ],
          ),
        ],
      ),

      // ── TEMEL TAMİR ────────────────────────────────────────────────────────
      _RepairCategory(
        title:
            l.t('🔧 Temel Tamir', '🔧 Basic Repairs', '🔧 Grundreparaturen'),
        color: const Color(0xFF43A047),
        items: [
          _RepairItem(
            title: l.t(
                'Su Borusu Sızdırıyor', 'Water Pipe Leaking', 'Wasserrohr leckt'),
            icon: Icons.water_damage,
            urgency: _Urgency.high,
            diagramType: _DiagramType.pipe,
            steps: l.isTr
                ? [
                    'Ana su vanasını kapat',
                    'Sızıntı noktasını tespit et ve kurula',
                    'Acil durum: izole bant veya su bağlantı bandıyla sar',
                    'Kalıcı çözüm: boruyu kes, yeni parça ekle',
                    'Ek yerlerini Teflon bantla sar',
                    'Suyu aç, sızdırmazlığı test et',
                    'PVC boru: yapıştırıcı + 10 dk kuruma süresi',
                    'Metal boru: kaynak veya kelepçe bağlantısı',
                  ]
                : l.isDe
                    ? [
                        'Hauptwasserhahn schließen',
                        'Leckstelle identifizieren und trocknen',
                        'Notfall: Isolierband wickeln',
                        'Dauerlösung: Rohr schneiden, neues Teil einsetzen',
                        'Verbindungen mit Teflonband umwickeln',
                        'Wasser aufdrehen, auf Dichtheit prüfen',
                        'PVC-Rohr: Kleber + 10 Min. Aushärten',
                        'Metallrohr: schweißen oder Schlauchschelle',
                      ]
                    : [
                        'Close the main water shutoff valve',
                        'Identify leak point and dry the area',
                        'Emergency: wrap with electrical or waterproof tape',
                        'Permanent fix: cut pipe, insert new section',
                        'Wrap joints with Teflon tape',
                        'Turn water back on, test for leaks',
                        'PVC pipe: use adhesive + 10 min cure time',
                        'Metal pipe: weld or use pipe clamp fitting',
                      ],
          ),
          _RepairItem(
            title: l.t('Kapı Kilidi Arızası', 'Lock Failure', 'Schloss defekt'),
            icon: Icons.lock_open,
            urgency: _Urgency.medium,
            diagramType: _DiagramType.none,
            steps: l.isTr
                ? [
                    'Kilit silindiri sıkışmışsa: kilit spreyi veya grafit tozu',
                    'Anahtarı döndürürken hafifçe bas',
                    'İçeriden kilitliyse: kredi kartı yöntemi (sefer kilidi)',
                    'Menteşeler gıcırdıyorsa: makine yağı',
                    'Kilit mekanizması kırıldıysa: silindiri söküp değiştir',
                    'Acil giriş: arka veya pencere girişini kontrol et',
                  ]
                : l.isDe
                    ? [
                        'Zylinder klemmt: Schlossspray oder Graphitpulver',
                        'Schlüssel beim Drehen leicht drücken',
                        'Innen verriegelt: Kreditkartenmethode',
                        'Quietschende Scharniere: Maschinenöl',
                        'Mechanismus kaputt: Zylinder ausbauen und ersetzen',
                        'Noteingang: Hintereingang oder Fenster prüfen',
                      ]
                    : [
                        'Cylinder sticking: lock spray or graphite powder',
                        'Apply light pressure while turning key',
                        'Locked from inside: credit card method',
                        'Squeaking hinges: apply machine oil',
                        'Mechanism broken: remove and replace cylinder',
                        'Emergency entry: check back door or window',
                      ],
          ),
          _RepairItem(
            title: l.t('Pencere / Cam Kırıldı', 'Broken Window', 'Fenster gebrochen'),
            icon: Icons.window,
            urgency: _Urgency.high,
            diagramType: _DiagramType.none,
            steps: l.isTr
                ? [
                    '⚠️ Kalın eldiven giy — keskin kenarlara dikkat',
                    'Büyük cam parçalarını dikkatle topla',
                    'Küçük kırıkları süpür, poşete koy',
                    'Geçici: plastik streç film veya naylon torba + bant',
                    'Soğuk hava: köpük veya karton + su geçirmez bant',
                    'Kalıcı: cam kesimciye ölçü ver ve değiştir',
                  ]
                : l.isDe
                    ? [
                        '⚠️ Dicke Handschuhe tragen — scharfe Kanten!',
                        'Große Glasscherben vorsichtig einsammeln',
                        'Kleine Splitter fegen, in Tüte entsorgen',
                        'Vorübergehend: Plastikfolie + Klebeband',
                        'Kälte: Schaumstoff oder Pappe + wasserdichtes Band',
                        'Dauerhaft: Glaserei nach Maß anfertigen lassen',
                      ]
                    : [
                        '⚠️ Wear thick gloves — sharp edges',
                        'Carefully collect large glass pieces',
                        'Sweep small shards into a bag for disposal',
                        'Temporary: plastic film or garbage bag + tape',
                        'Cold weather: foam or cardboard + waterproof tape',
                        'Permanent: have glass cut to size and replaced',
                      ],
          ),
        ],
      ),
    ];
  }
}

// ── Models ────────────────────────────────────────────────────────────────────

enum _Urgency { low, medium, high, critical }

enum _DiagramType { none, flatTire, battery, overheat, fuse, generator, pipe }

class _RepairCategory {
  final String title;
  final Color color;
  final List<_RepairItem> items;
  const _RepairCategory(
      {required this.title, required this.color, required this.items});
}

class _RepairItem {
  final String title;
  final IconData icon;
  final _Urgency urgency;
  final _DiagramType diagramType;
  final List<String> steps;
  const _RepairItem({
    required this.title,
    required this.icon,
    required this.urgency,
    required this.diagramType,
    required this.steps,
  });
}

// ── Category Section ──────────────────────────────────────────────────────────

class _CategorySection extends StatelessWidget {
  final ThemeProvider tp;
  final _RepairCategory cat;
  final LangHelper l;
  const _CategorySection(
      {required this.tp, required this.cat, required this.l});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(cat.title,
                style: TextStyle(
                    color: cat.color,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          ),
          ...cat.items.map((item) => _RepairCard(tp: tp, item: item, l: l)),
          const SizedBox(height: 6),
        ],
      );
}

// ── Repair Card ───────────────────────────────────────────────────────────────

class _RepairCard extends StatefulWidget {
  final ThemeProvider tp;
  final _RepairItem item;
  final LangHelper l;
  const _RepairCard({required this.tp, required this.item, required this.l});

  @override
  State<_RepairCard> createState() => _RepairCardState();
}

class _RepairCardState extends State<_RepairCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  int _step = 0;
  late final AnimationController _diagramCtrl;

  @override
  void initState() {
    super.initState();
    _diagramCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 5))
      ..repeat();
  }

  @override
  void dispose() {
    _diagramCtrl.dispose();
    super.dispose();
  }

  Color get _uc => switch (widget.item.urgency) {
        _Urgency.critical => const Color(0xFFE53935),
        _Urgency.high => const Color(0xFFFF7043),
        _Urgency.medium => const Color(0xFFFFB300),
        _Urgency.low => const Color(0xFF43A047),
      };

  String _urgencyLabel(LangHelper l) => switch (widget.item.urgency) {
        _Urgency.critical => l.t('KRİTİK', 'CRITICAL', 'KRITISCH'),
        _Urgency.high => l.t('YÜKSEK', 'HIGH', 'HOCH'),
        _Urgency.medium => l.t('ORTA', 'MEDIUM', 'MITTEL'),
        _Urgency.low => l.t('DÜŞÜK', 'LOW', 'NIEDRIG'),
      };

  @override
  Widget build(BuildContext context) {
    final tp = widget.tp;
    final item = widget.item;
    final l = widget.l;
    final uc = _uc;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: uc.withValues(alpha: 0.28)),
      ),
      child: Column(children: [
        // Header
        GestureDetector(
          onTap: () => setState(() {
            _expanded = !_expanded;
            if (_expanded) _step = 0;
          }),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: uc.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(item.icon, color: uc, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(item.title,
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: uc.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(_urgencyLabel(l),
                          style: TextStyle(
                              color: uc,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 6),
                    Text('${item.steps.length} ${l.t("adım", "steps", "Schritte")}',
                        style: TextStyle(
                            color: tp.textSecondary, fontSize: 11)),
                  ]),
                ]),
              ),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                  color: uc, size: 20),
            ]),
          ),
        ),

        // Expanded content
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(children: [
              // Diagram
              if (item.diagramType != _DiagramType.none) ...[
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF080810),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: uc.withValues(alpha: 0.2)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: AnimatedBuilder(
                    animation: _diagramCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: _RepairScenePainter(
                        type: item.diagramType,
                        progress: _diagramCtrl.value,
                        color: uc,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Progress bar
              Row(children: [
                Text(
                  '${l.t("Adım", "Step", "Schritt")} ${_step + 1} / ${item.steps.length}',
                  style: TextStyle(
                      color: uc, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / item.steps.length,
                      backgroundColor: uc.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(uc),
                      minHeight: 5,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),

              // Step
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: uc.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: uc.withValues(alpha: 0.22)),
                ),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration:
                        BoxDecoration(color: uc, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text('${_step + 1}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(item.steps[_step],
                        style: TextStyle(
                            color: tp.textPrimary,
                            fontSize: 14,
                            height: 1.55)),
                  ),
                ]),
              ),
              const SizedBox(height: 10),

              // Navigation
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _step > 0
                        ? () => setState(() => _step--)
                        : null,
                    icon: const Icon(Icons.arrow_back_ios, size: 14),
                    label: Text(l.t('Geri', 'Back', 'Zurück')),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: uc,
                        side: BorderSide(
                            color: uc.withValues(alpha: 0.5))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _step < item.steps.length - 1
                        ? () => setState(() => _step++)
                        : null,
                    icon: Icon(
                        _step < item.steps.length - 1
                            ? Icons.arrow_forward_ios
                            : Icons.check_circle,
                        size: 14),
                    label: Text(_step < item.steps.length - 1
                        ? l.t('İleri', 'Next', 'Weiter')
                        : l.t('✓ Tamam', '✓ Done', '✓ Fertig')),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: uc,
                        foregroundColor: Colors.white),
                  ),
                ),
              ]),
            ]),
          ),
      ]),
    );
  }
}

// ── Info Banner ───────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  final ThemeProvider tp;
  final IconData icon;
  final Color color;
  final String text;
  const _InfoBanner(
      {required this.tp,
      required this.icon,
      required this.color,
      required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      color: tp.textSecondary,
                      fontSize: 13,
                      height: 1.4))),
        ]),
      );
}

// ── Repair Diagram Painter ────────────────────────────────────────────────────

class _RepairScenePainter extends CustomPainter {
  final _DiagramType type;
  final double progress;
  final Color color;

  _RepairScenePainter(
      {required this.type, required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Grid background
    final gP = Paint()
      ..color = color.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    const gs = 20.0;
    final off = (progress * gs) % gs;
    for (double x = off; x < size.width; x += gs) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gP);
    }
    for (double y = off; y < size.height; y += gs) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gP);
    }

    switch (type) {
      case _DiagramType.flatTire:
        _paintFlatTire(canvas, size, progress, color);
      case _DiagramType.battery:
        _paintBattery(canvas, size, progress, color);
      case _DiagramType.overheat:
        _paintOverheat(canvas, size, progress, color);
      case _DiagramType.fuse:
        _paintFuse(canvas, size, progress, color);
      case _DiagramType.generator:
        _paintGenerator(canvas, size, progress, color);
      case _DiagramType.pipe:
        _paintPipe(canvas, size, progress, color);
      case _DiagramType.none:
        break;
    }
  }

  @override
  bool shouldRepaint(_RepairScenePainter old) => old.progress != progress;
}

void _rlbl(Canvas c, String text, Offset o, Color col, double sz) {
  (TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: col, fontSize: sz, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr)
    ..layout())
      .paint(c, o);
}

// ── Flat Tire ─────────────────────────────────────────────────────────────────

void _paintFlatTire(Canvas c, Size s, double t, Color col) {
  final cx = s.width / 2;
  final cy = s.height / 2;

  // Car body
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 16), width: 120, height: 36),
        const Radius.circular(8)),
    Paint()..color = const Color(0xFF37474F),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 4, cy - 30), width: 72, height: 24),
        const Radius.circular(6)),
    Paint()..color = const Color(0xFF455A64),
  );

  // Normal left tire
  c.drawCircle(Offset(cx - 42, cy + 10), 16,
      Paint()..color = const Color(0xFF212121));
  c.drawCircle(Offset(cx - 42, cy + 10), 9,
      Paint()..color = const Color(0xFF424242));

  // Flat right tire
  final flat = math.sin(t * math.pi * 1.2).abs() * 0.3 + 0.28;
  c.drawOval(
    Rect.fromCenter(
        center: Offset(cx + 42, cy + 10 + flat * 7),
        width: 32,
        height: 32 * (1 - flat * 0.55)),
    Paint()..color = const Color(0xFF212121),
  );
  _rlbl(c, '💨', Offset(cx + 50, cy - 6), col, 13);
  _rlbl(c, 'FLAT', Offset(cx + 28, cy + 24), col, 8);

  // Jack rising
  final jackH = 6 + t * 14;
  c.drawRect(
    Rect.fromCenter(
        center: Offset(cx + 70, cy + 14 - jackH / 2), width: 10, height: jackH),
    Paint()..color = const Color(0xFF78909C).withValues(alpha: 0.8),
  );
  _rlbl(c, '🔧', Offset(cx + 64, cy + 20), Colors.white54, 10);

  // Spare (appears after t>0.5)
  if (t > 0.5) {
    final a = ((t - 0.5) * 2).clamp(0.0, 1.0);
    c.drawCircle(Offset(cx - 78, cy - 10), 13,
        Paint()..color = const Color(0xFF1B5E20).withValues(alpha: a));
    c.drawCircle(Offset(cx - 78, cy - 10), 7,
        Paint()..color = const Color(0xFF43A047).withValues(alpha: a));
    _rlbl(c, '✓', Offset(cx - 83, cy - 18),
        const Color(0xFF43A047).withValues(alpha: a), 10);
  }
}

// ── Battery Jump ──────────────────────────────────────────────────────────────

void _paintBattery(Canvas c, Size s, double t, Color col) {
  final cx = s.width / 2;
  final cy = s.height / 2;

  // Dead battery
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 52, cy), width: 56, height: 40),
        const Radius.circular(5)),
    Paint()..color = const Color(0xFF37474F),
  );
  _rlbl(c, 'DEAD', Offset(cx - 66, cy - 5), const Color(0xFFE53935), 8);
  _rlbl(c, '🔋', Offset(cx - 58, cy + 5), Colors.white38, 11);

  // Donor battery
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 52, cy), width: 56, height: 40),
        const Radius.circular(5)),
    Paint()..color = const Color(0xFF1B5E20),
  );
  _rlbl(c, 'DONOR', Offset(cx + 34, cy - 5), const Color(0xFF43A047), 8);
  _rlbl(c, '🔋', Offset(cx + 46, cy + 5), Colors.white70, 11);

  // Terminals
  for (final dx in [-52.0, 52.0]) {
    c.drawCircle(Offset(cx + dx - 12, cy - 20), 4,
        Paint()..color = const Color(0xFFE53935));
    c.drawCircle(Offset(cx + dx + 12, cy - 20), 4,
        Paint()..color = const Color(0xFF212121));
  }

  // Red cable (+ to +)
  final rProg = (t / 0.45).clamp(0.0, 1.0);
  final redPath = Path()
    ..moveTo(cx - 52 - 12, cy - 20)
    ..quadraticBezierTo(cx, cy - 58, cx + 52 - 12, cy - 20);
  final redMetrics = redPath.computeMetrics().first;
  c.drawPath(
    redMetrics.extractPath(0, redMetrics.length * rProg),
    Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round,
  );

  // Black cable (- to body)
  final bProg = ((t - 0.45) / 0.45).clamp(0.0, 1.0);
  if (bProg > 0) {
    final blackPath = Path()
      ..moveTo(cx + 52 + 12, cy - 20)
      ..quadraticBezierTo(cx, cy + 22, cx - 52 + 12, cy - 20);
    final bm = blackPath.computeMetrics().first;
    c.drawPath(
      bm.extractPath(0, bm.length * bProg),
      Paint()
        ..color = const Color(0xFF546E7A)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  // Spark
  if (t > 0.55) {
    final sp = math.sin(t * math.pi * 8).abs();
    c.drawCircle(Offset(cx, cy - 42), 3 + sp * 4,
        Paint()
          ..color = const Color(0xFFFFD54F).withValues(alpha: sp * 0.85));
  }

  // Step label
  final step = t < 0.45 ? '① Kırmızı: + → +' : t < 0.9 ? '② Siyah: − → Gövde' : '③ Çalıştır';
  _rlbl(c, step, Offset(cx - 56, cy + 32), col, 9);
}

// ── Overheat ──────────────────────────────────────────────────────────────────

void _paintOverheat(Canvas c, Size s, double t, Color col) {
  final cx = s.width / 2;
  final cy = s.height / 2;
  final heatCol = Color.lerp(const Color(0xFFFF8F00), const Color(0xFFE53935),
      math.sin(t * math.pi * 2).abs())!;

  // Engine block
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 8), width: 90, height: 54),
        const Radius.circular(7)),
    Paint()..color = const Color(0xFF37474F),
  );

  // Radiator
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 22), width: 64, height: 20),
        const Radius.circular(3)),
    Paint()..color = const Color(0xFF546E7A),
  );
  for (var i = -22.0; i < 26; i += 8) {
    c.drawLine(Offset(cx + i, cy - 31), Offset(cx + i, cy - 13),
        Paint()..color = const Color(0xFF78909C)..strokeWidth = 1.5);
  }

  // Temperature gauge
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 52, cy - 28, 9, 56), const Radius.circular(4)),
    Paint()..color = const Color(0xFF212121),
  );
  final th = 8 + t * 42;
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 53, cy + 26 - th, 7, th), const Radius.circular(3)),
    Paint()..color = heatCol,
  );
  _rlbl(c, '🌡', Offset(cx + 49, cy - 32), heatCol, 12);

  // Steam clouds
  for (var i = 0; i < 4; i++) {
    final phase = (t + i * 0.25) % 1.0;
    final sy = cy - 34 - phase * 44;
    final sa = (1 - phase).clamp(0.0, 1.0) * 0.55;
    final sx = cx - 16 + i * 11 + math.sin(phase * math.pi * 3) * 4;
    c.drawCircle(Offset(sx, sy), 3 + phase * 7,
        Paint()..color = Colors.white.withValues(alpha: sa));
  }

  // STOP warning (blinks)
  if (math.sin(t * math.pi * 5) > 0) {
    _rlbl(c, '🔴 KAPAT!', Offset(cx - 68, cy - 56),
        const Color(0xFFE53935), 10);
  }

  if (t > 0.55) {
    final a = ((t - 0.55) / 0.45).clamp(0.0, 1.0);
    _rlbl(c, '⏳ 30 dk bekle', Offset(cx - 52, cy + 46),
        Colors.white.withValues(alpha: a), 9);
  }
}

// ── Fuse ──────────────────────────────────────────────────────────────────────

void _paintFuse(Canvas c, Size s, double t, Color col) {
  final cx = s.width / 2;
  final cy = s.height / 2;

  // Fuse box
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 10, cy), width: 130, height: 84),
        const Radius.circular(6)),
    Paint()..color = const Color(0xFF37474F),
  );

  final positions = [
    for (var row = 0; row < 3; row++)
      for (var col2 = 0; col2 < 4; col2++)
        Offset(cx - 52 + col2 * 32.0, cy - 22 + row * 25.0),
  ];
  final amps = [10, 15, 20, 5, 30, 10, 15, 20, 25, 5, 10, 30];

  for (var i = 0; i < positions.length; i++) {
    final isBlown = i == 4;
    final blinkOn = isBlown ? math.sin(t * math.pi * 6) > 0 : true;
    final fuseCol = isBlown
        ? (blinkOn ? const Color(0xFFE53935) : Colors.black)
        : (i < 4 ? const Color(0xFF43A047) : const Color(0xFF1E88E5));

    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: positions[i], width: 20, height: 12),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFF212121),
    );

    if (!isBlown || blinkOn) {
      if (isBlown) {
        // Broken wire
        c.drawLine(
          Offset(positions[i].dx - 7, positions[i].dy),
          Offset(positions[i].dx, positions[i].dy - 5),
          Paint()..color = fuseCol..strokeWidth = 1.5,
        );
        c.drawLine(
          Offset(positions[i].dx, positions[i].dy - 5),
          Offset(positions[i].dx + 7, positions[i].dy),
          Paint()..color = fuseCol..strokeWidth = 1.5,
        );
      } else {
        c.drawLine(
          Offset(positions[i].dx - 7, positions[i].dy),
          Offset(positions[i].dx + 7, positions[i].dy),
          Paint()..color = fuseCol..strokeWidth = 2,
        );
      }
    }
    _rlbl(c, '${amps[i]}A', Offset(positions[i].dx - 8, positions[i].dy + 8),
        Colors.white38, 7);
  }

  // Arrow pointing to blown fuse
  _rlbl(c, '⬆', Offset(positions[4].dx - 5, positions[4].dy - 22), col, 11);

  // Multimeter
  if (t > 0.5) {
    final a = ((t - 0.5) / 0.5).clamp(0.0, 1.0);
    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx + 62, cy - 8), width: 28, height: 38),
          const Radius.circular(5)),
      Paint()..color = const Color(0xFF1B5E20).withValues(alpha: a),
    );
    _rlbl(c, '⚡', Offset(cx + 52, cy - 18),
        const Color(0xFF43A047).withValues(alpha: a), 11);
    _rlbl(c, '0.0V', Offset(cx + 51, cy - 3),
        const Color(0xFF43A047).withValues(alpha: a), 8);
  }
}

// ── Generator ─────────────────────────────────────────────────────────────────

void _paintGenerator(Canvas c, Size s, double t, Color col) {
  final cx = s.width / 2;
  final cy = s.height / 2 + 6;

  // Body
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 110, height: 54),
        const Radius.circular(9)),
    Paint()..color = const Color(0xFF455A64),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 28, cy), width: 44, height: 40),
        const Radius.circular(5)),
    Paint()..color = const Color(0xFF37474F),
  );

  // Rotating engine fan
  final angle = t * math.pi * 7;
  c.save();
  c.translate(cx - 28, cy);
  c.rotate(angle);
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2;
    c.drawLine(
      Offset(7 * math.cos(a), 7 * math.sin(a)),
      Offset(14 * math.cos(a), 14 * math.sin(a)),
      Paint()
        ..color = const Color(0xFF78909C)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }
  c.drawCircle(Offset.zero, 6, Paint()..color = const Color(0xFF90A4AE));
  c.restore();

  // Socket
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 34, cy), width: 24, height: 24),
        const Radius.circular(5)),
    Paint()..color = const Color(0xFF212121),
  );
  c.drawCircle(Offset(cx + 28, cy), 4, Paint()..color = const Color(0xFFE53935));
  c.drawCircle(
      Offset(cx + 40, cy),
      4,
      Paint()
        ..color = const Color(0xFF212121)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);

  // Output waves
  final wP = Paint()
    ..color = col.withValues(alpha: 0.55)
    ..strokeWidth = 1.5
    ..style = PaintingStyle.stroke;
  for (var i = 0; i < 3; i++) {
    final wr = 7.0 + i * 6 + (t * 6) % 6;
    c.drawArc(
      Rect.fromCenter(center: Offset(cx + 56, cy), width: wr * 2, height: wr * 1.3),
      -math.pi / 2, math.pi, false, wP,
    );
  }

  // CO warning
  _rlbl(c, '⚠️ Açık Hava!', Offset(cx - 58, cy - 38),
      const Color(0xFFFFB300), 9);

  // Watt output
  final w = (t * 900).toInt();
  _rlbl(c, '⚡ $w W', Offset(cx + 28, cy + 34), col, 9);
}

// ── Pipe ──────────────────────────────────────────────────────────────────────

void _paintPipe(Canvas c, Size s, double t, Color col) {
  final cx = s.width / 2;
  final cy = s.height / 2;

  // Main pipe
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 148, height: 20),
        const Radius.circular(10)),
    Paint()..color = const Color(0xFF546E7A),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 144, height: 13),
        const Radius.circular(6)),
    Paint()..color = const Color(0xFF1565C0).withValues(alpha: 0.35),
  );

  // Leak
  final leakX = cx + 18.0;
  c.drawOval(
    Rect.fromCenter(center: Offset(leakX, cy + 9), width: 12, height: 7),
    Paint()..color = const Color(0xFF1E88E5).withValues(alpha: 0.55),
  );

  // Water drops
  final dp = (t * 3) % 1.0;
  for (var i = 0; i < 3; i++) {
    final phase = (dp + i * 0.33) % 1.0;
    final dy = cy + 11 + phase * 28;
    c.drawOval(
      Rect.fromCenter(
          center: Offset(leakX + math.sin(phase * math.pi) * 3, dy),
          width: 4,
          height: 6),
      Paint()
        ..color =
            const Color(0xFF1E88E5).withValues(alpha: (1 - phase) * 0.75),
    );
  }

  // Tape wrapping (t > 0.45)
  if (t > 0.45) {
    final tp2 = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    final tw = 3 + tp2 * 28;
    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(leakX, cy), width: tw, height: 24),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFF1A1A1A).withValues(alpha: tp2 * 0.88),
    );
    c.drawLine(
        Offset(leakX - tw / 2, cy - 9),
        Offset(leakX + tw / 2, cy - 9),
        Paint()
          ..color = const Color(0xFF424242).withValues(alpha: tp2 * 0.45)
          ..strokeWidth = 0.8);
    if (tp2 > 0.8) {
      _rlbl(c, '✓', Offset(leakX - 4, cy + 18),
          const Color(0xFF43A047), 11);
    }
  }

  // Main valve (left)
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 67, cy), width: 12, height: 28),
        const Radius.circular(4)),
    Paint()..color = const Color(0xFF78909C),
  );
  final valveCol =
      t < 0.25 ? const Color(0xFFE53935) : const Color(0xFF43A047);
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx - 67, cy - 18), width: 18, height: 7),
        const Radius.circular(3)),
    Paint()..color = valveCol,
  );
  _rlbl(c, t < 0.25 ? 'AÇIK' : 'KAPALI', Offset(cx - 81, cy - 32),
      valveCol, 8);
}
