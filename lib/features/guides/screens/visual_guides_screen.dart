import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../core/utils/lang_helper.dart';

class VisualGuidesScreen extends StatelessWidget {
  const VisualGuidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final l = LangHelper.of(context);
    final guides = _buildGuides(l);

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(l.t('Görsel Rehberler', 'Visual Guides', 'Visuelle Anleitungen')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Row(children: [
              Icon(Icons.wifi_off, size: 13, color: tp.textSecondary),
              const SizedBox(width: 4),
              Text('offline',
                  style: TextStyle(color: tp.textSecondary, fontSize: 11)),
            ]),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: guides.length,
        itemBuilder: (ctx, i) => _GuideCard(tp: tp, guide: guides[i], l: l),
      ),
    );
  }

  List<_GuideData> _buildGuides(LangHelper l) => [
        _GuideData(
          title: l.t('Turnike Uygulama', 'Tourniquet Application', 'Stauband anlegen'),
          subtitle: l.t('Ciddi kanama kontrolü · 5-7 cm yara üstü',
              'Severe bleeding control · 5-7 cm above wound',
              'Schwere Blutungskontrolle · 5-7 cm über der Wunde'),
          color: const Color(0xFFE53935),
          icon: Icons.healing,
          painter: _TourniquetPainter(),
          steps: l.isTr
              ? [
                  'Kolu veya bacağı yukarı kaldır',
                  'Bandı yaranın 5-7 cm yukarısına geçir',
                  'Raptiye mandalını kilitle',
                  'Windlass çubuğunu döndür — kan duruncaya kadar',
                  'Çubuğu mandalın içine kilitle',
                  'Uygulama zamanını yaz — SAATİ UNUTMA!',
                  'Çıkarmayı düşünme — sadece tıbbi personel çıkarır',
                ]
              : l.isDe
                  ? [
                      'Arm oder Bein hochhalten',
                      'Band 5-7 cm über Wunde anlegen',
                      'Schnalle sichern',
                      'Windlass drehen bis Blutung stoppt',
                      'Windlass im Clip sichern',
                      'Anlagezeit notieren — NICHT VERGESSEN!',
                      'Nicht entfernen — nur medizinisches Personal',
                    ]
                  : [
                      'Elevate arm or leg',
                      'Place band 5-7 cm above wound',
                      'Secure the buckle',
                      'Rotate windlass until bleeding stops',
                      'Lock windlass in clip',
                      'Write application time — DO NOT FORGET!',
                      'Do not remove — medical personnel only',
                    ],
          warningText: l.t('⏱ En fazla 2 saat — daha uzun → doku hasarı',
              '⏱ Maximum 2 hours — longer → tissue damage',
              '⏱ Maximal 2 Stunden — länger → Gewebeschaden'),
        ),
        _GuideData(
          title: l.t('CPR (Kalp Masajı)', 'CPR (Chest Compressions)',
              'HLW (Herzdruckmassage)'),
          subtitle: l.t('Kalp durması · 30 bası : 2 nefes',
              'Cardiac arrest · 30 compressions : 2 breaths',
              'Herzstillstand · 30 Drückungen : 2 Beatmungen'),
          color: const Color(0xFFE91E63),
          icon: Icons.favorite,
          painter: _CPRPainter(),
          steps: l.isTr
              ? [
                  'Kişi yanıt vermiyor — omuzdan sarsarak kontrol et',
                  '112\'yi ara veya birine ara ettir',
                  'Göğüs ortasına iki el koy',
                  '5-6 cm derinliğinde, dakikada 100-120 bası',
                  '30 basıda bir ağız ağız: 2 nefes',
                  'AED varsa hemen tak ve aç',
                  'Yorulursan değiştir — dur!',
                ]
              : l.isDe
                  ? [
                      'Person nicht ansprechbar — Schulter schütteln',
                      '112 anrufen oder rufen lassen',
                      'Beide Hände auf Brustmitte',
                      '5-6 cm tief, 100-120/min',
                      'Nach 30 Drückungen: 2 Atemspenden',
                      'AED sofort anlegen und einschalten',
                      'Bei Erschöpfung: wechseln lassen',
                    ]
                  : [
                      'Person unresponsive — check by shaking shoulder',
                      'Call 112 or have someone call',
                      'Place both hands on center of chest',
                      '5-6 cm deep, 100-120 per minute',
                      'After 30 compressions: 2 rescue breaths',
                      'Attach AED immediately if available',
                      'Switch rescuers when tired — do not stop!',
                    ],
          warningText: l.t('💉 Kaburga kırıkları normal — bası devam etmeli',
              '💉 Rib fractures are normal — keep compressing',
              '💉 Rippenbrüche sind normal — weiter drücken'),
        ),
        _GuideData(
          title: l.t('Heimlich Manevrası', 'Heimlich Maneuver', 'Heimlich-Griff'),
          subtitle: l.t('Boğulma · Bilinçli yetişkin için',
              'Choking · For conscious adult',
              'Ersticken · Für bewussten Erwachsenen'),
          color: const Color(0xFF7E57C2),
          icon: Icons.air,
          painter: _HeimlichPainter(),
          steps: l.isTr
              ? [
                  'Öksürebiliyorsa → öksürtmeye devam et',
                  'Öksüremiyorsa → arkasına geç',
                  'Bir ayağı önde, denge pozisyonu al',
                  'Bir elini yumruk yap — göbeğin 2 parmak üstü',
                  'Diğer elle yumruğu kavra',
                  '5 sert içe-yukarı it hareketi yap',
                  'Çıkana veya bilinci kapanana kadar devam et',
                ]
              : l.isDe
                  ? [
                      'Kann husten → husten lassen',
                      'Kann nicht husten → hinter Person stellen',
                      'Einen Fuß vor, stabile Position',
                      'Eine Faust 2 Finger über Nabel',
                      'Andere Hand um Faust legen',
                      '5 kräftige Stöße nach innen-oben',
                      'Bis Fremdkörper raus oder Bewusstlosigkeit',
                    ]
                  : [
                      'Can cough → encourage coughing',
                      'Cannot cough → stand behind person',
                      'One foot forward, stable stance',
                      'Make a fist 2 fingers above navel',
                      'Grab fist with other hand',
                      '5 firm inward-upward thrusts',
                      'Continue until object out or unconscious',
                    ],
          warningText: l.t('⚠️ Bilinç kapanırsa → yere yatır → CPR başlat',
              '⚠️ If unconscious → lay down → start CPR',
              '⚠️ Bewusstlos → hinlegen → HLW beginnen'),
        ),
        _GuideData(
          title: l.t('Kurtarma Pozisyonu', 'Recovery Position', 'Stabile Seitenlage'),
          subtitle: l.t('Bilinçsiz · Solunumu var · Hava yolu açık tut',
              'Unconscious · Breathing · Keep airway open',
              'Bewusstlos · Atmet · Atemweg freihalten'),
          color: const Color(0xFF43A047),
          icon: Icons.airline_seat_flat,
          painter: _RecoveryPainter(),
          steps: l.isTr
              ? [
                  'Kişi yanıt vermiyor ama nefes alıyor',
                  'Yakınındaki kolu L şeklinde aç',
                  'Diğer elini yanağının altına koy',
                  'Uzak dizini bükerek öne çek',
                  'Kendine doğru çekerek yan yatır',
                  'Başı hafifçe geriye eğ — hava yolu açık',
                  '112 gelene kadar pozisyonu koru',
                ]
              : l.isDe
                  ? [
                      'Person bewusstlos aber atmet',
                      'Nahen Arm im rechten Winkel strecken',
                      'Anderen Handrücken an Wange halten',
                      'Entferntes Knie beugen',
                      'Person zu dir drehen',
                      'Kopf leicht zurückneigen — Atemweg frei',
                      'Bis 112 ankommt in Position halten',
                    ]
                  : [
                      'Person unconscious but breathing',
                      'Place near arm at right angle',
                      'Hold back of other hand against cheek',
                      'Bend far knee',
                      'Roll person toward you',
                      'Tilt head back slightly — airway open',
                      'Hold position until 112 arrives',
                    ],
          warningText: l.t('🔄 Her 30 dakikada bir tarafı değiştir',
              '🔄 Switch sides every 30 minutes',
              '🔄 Alle 30 Minuten Seite wechseln'),
        ),
        _GuideData(
          title: l.t('Atel (Splint) Uygulama', 'Splinting a Fracture',
              'Schienung einer Fraktur'),
          subtitle: l.t('Kırık hareketsizleştirme · Kolu veya bacağı sabitle',
              'Fracture immobilization · Stabilize arm or leg',
              'Frakturimmobilisierung · Arm oder Bein stabilisieren'),
          color: const Color(0xFFFF7043),
          icon: Icons.hardware,
          painter: _SplintPainter(),
          steps: l.isTr
              ? [
                  'Hareketi durdur — kırığı yerine oturtmaya çalışma!',
                  'Atel materyali hazırla: tahta, dal veya rulo bez',
                  'Atel uzunluğu: kırığın her iki yanındaki eklemi kapsamalı',
                  'Atel altına ince dolgu koy (bez, giysi)',
                  'Kırığın 3 noktasında bağla — doğrudan üstüne değil',
                  'Sıkılık testi: 1 parmak rahat geçmeli',
                  'Renk-ısı-his takibi: 15 dakikada bir',
                ]
              : l.isDe
                  ? [
                      'Bewegung stoppen — Knochen NICHT einrenken!',
                      'Schienenmaterial: Brett, Ast, Verbandrolle',
                      'Länge: beide Gelenke neben Fraktur abdecken',
                      'Polsterung unter Schiene legen',
                      'An 3 Stellen binden — nicht direkt auf Fraktur',
                      'Enge prüfen: 1 Finger muss darunter passen',
                      'Farbe-Wärme-Gefühl alle 15 Minuten prüfen',
                    ]
                  : [
                      'Stop movement — do NOT try to set the bone!',
                      'Splint material: board, branch, rolled cloth',
                      'Length: must cover joints on both sides of fracture',
                      'Place thin padding under splint',
                      'Tie at 3 points — not directly over fracture',
                      'Snugness test: 1 finger must fit underneath',
                      'Check color-warmth-sensation every 15 minutes',
                    ],
          warningText: l.t(
              '🩸 Açık kırık: yabancı cismi çıkarma — steril bezle kapat',
              '🩸 Open fracture: don\'t remove object — cover with sterile cloth',
              '🩸 Offene Fraktur: Fremdkörper nicht entfernen — steril abdecken'),
        ),
      ];
}

// ── Guide Data ────────────────────────────────────────────────────────────────

class _GuideData {
  final String title, subtitle, warningText;
  final Color color;
  final IconData icon;
  final _MedicalPainter painter;
  final List<String> steps;

  const _GuideData({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.painter,
    required this.steps,
    required this.warningText,
  });
}

// ── Guide Card ────────────────────────────────────────────────────────────────

class _GuideCard extends StatefulWidget {
  final ThemeProvider tp;
  final _GuideData guide;
  final LangHelper l;
  const _GuideCard({required this.tp, required this.guide, required this.l});

  @override
  State<_GuideCard> createState() => _GuideCardState();
}

class _GuideCardState extends State<_GuideCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _expanded = false;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = widget.tp;
    final g = widget.guide;
    final l = widget.l;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: g.color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: g.color.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: [
        // ── Header ──────────────────────────────────────────────────────────
        GestureDetector(
          onTap: () => setState(() {
            _expanded = !_expanded;
            if (_expanded) _step = 0;
          }),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: g.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: g.color.withValues(alpha: 0.35)),
                ),
                child: Icon(g.icon, color: g.color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(g.title,
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(g.subtitle,
                      style: TextStyle(
                          color: tp.textSecondary,
                          fontSize: 11,
                          height: 1.3)),
                  const SizedBox(height: 5),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: g.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                          '${g.steps.length} ${l.t("adım", "steps", "Schritte")}',
                          style: TextStyle(
                              color: g.color,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ]),
              ),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 250),
                child:
                    Icon(Icons.keyboard_arrow_down, color: g.color, size: 24),
              ),
            ]),
          ),
        ),

        // ── Expanded ─────────────────────────────────────────────────────────
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: _ExpandedBody(
            tp: tp,
            guide: g,
            l: l,
            ctrl: _ctrl,
            step: _step,
            onStepChanged: (s) => setState(() => _step = s),
          ),
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
      ]),
    );
  }
}

// ── Expanded Body ─────────────────────────────────────────────────────────────

class _ExpandedBody extends StatelessWidget {
  final ThemeProvider tp;
  final _GuideData guide;
  final LangHelper l;
  final AnimationController ctrl;
  final int step;
  final ValueChanged<int> onStepChanged;

  const _ExpandedBody({
    required this.tp,
    required this.guide,
    required this.l,
    required this.ctrl,
    required this.step,
    required this.onStepChanged,
  });

  @override
  Widget build(BuildContext context) {
    final g = guide;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(children: [
        // ── Animation canvas ─────────────────────────────────────────────
        Container(
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF080810),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: g.color.withValues(alpha: 0.2)),
          ),
          clipBehavior: Clip.antiAlias,
          child: AnimatedBuilder(
            animation: ctrl,
            builder: (_, __) => CustomPaint(
              painter: _ScenePainter(
                inner: g.painter,
                progress: ctrl.value,
                color: g.color,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // ── Warning ──────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: g.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: g.color.withValues(alpha: 0.3)),
          ),
          child: Text(g.warningText,
              style: TextStyle(
                  color: g.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),

        // ── Step progress ─────────────────────────────────────────────────
        Row(children: [
          Text(
            '${l.t("Adım", "Step", "Schritt")} ${step + 1} / ${g.steps.length}',
            style: TextStyle(
                color: g.color,
                fontSize: 11,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (step + 1) / g.steps.length,
                backgroundColor: g.color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(g.color),
                minHeight: 5,
              ),
            ),
          ),
        ]),
        const SizedBox(height: 10),

        // ── Step content ──────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: g.color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: g.color.withValues(alpha: 0.2)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28,
              height: 28,
              decoration:
                  BoxDecoration(color: g.color, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text('${step + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(g.steps[step],
                  style: TextStyle(
                      color: tp.textPrimary,
                      fontSize: 14,
                      height: 1.55)),
            ),
          ]),
        ),
        const SizedBox(height: 12),

        // ── Navigation ────────────────────────────────────────────────────
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed:
                  step > 0 ? () => onStepChanged(step - 1) : null,
              icon: const Icon(Icons.arrow_back_ios, size: 14),
              label: Text(l.t('Geri', 'Back', 'Zurück')),
              style: OutlinedButton.styleFrom(
                foregroundColor: g.color,
                side:
                    BorderSide(color: g.color.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: step < g.steps.length - 1
                  ? () => onStepChanged(step + 1)
                  : null,
              icon: Icon(
                  step < g.steps.length - 1
                      ? Icons.arrow_forward_ios
                      : Icons.check_circle,
                  size: 14),
              label: Text(step < g.steps.length - 1
                  ? l.t('İleri', 'Next', 'Weiter')
                  : l.t('✓ Tamam', '✓ Done', '✓ Fertig')),
              style: ElevatedButton.styleFrom(
                backgroundColor: g.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ]),

        // ── All steps accordion ───────────────────────────────────────────
        const SizedBox(height: 12),
        Material(
          type: MaterialType.transparency,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                  l.t('Tüm adımlar', 'All steps', 'Alle Schritte'),
                  style: TextStyle(
                      color: tp.textSecondary, fontSize: 12)),
              iconColor: tp.textSecondary,
              collapsedIconColor: tp.textSecondary,
              children: g.steps
                  .asMap()
                  .entries
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: e.key <= step
                                  ? g.color
                                : g.color.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                              e.key < step
                                  ? Icons.check
                                  : Icons.circle,
                              size: 10,
                              color: e.key <= step
                                  ? Colors.white
                                  : g.color),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(e.value,
                                style: TextStyle(
                                    color: e.key == step
                                        ? tp.textPrimary
                                        : tp.textSecondary,
                                    fontSize: 12,
                                    fontWeight: e.key == step
                                        ? FontWeight.bold
                                        : FontWeight.normal))),
                      ]),
                    ))
                .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Scene Painter (grid + medical animation) ──────────────────────────────────

class _ScenePainter extends CustomPainter {
  final _MedicalPainter inner;
  final double progress;
  final Color color;

  _ScenePainter(
      {required this.inner, required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Animated grid background
    final gridP = Paint()
      ..color = color.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    const step = 22.0;
    final offset = (progress * step) % step;
    for (double x = -step + offset; x < size.width + step; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridP);
    }
    for (double y = -step + offset; y < size.height + step; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridP);
    }
    // Center crosshair
    canvas.drawLine(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height),
        Paint()..color = color.withValues(alpha: 0.06)..strokeWidth = 1);
    canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        Paint()..color = color.withValues(alpha: 0.06)..strokeWidth = 1);
    // Medical animation
    inner.paintAnimated(canvas, size, progress, color);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.progress != progress;
}

// ── Abstract base ─────────────────────────────────────────────────────────────

abstract class _MedicalPainter {
  void paintAnimated(Canvas canvas, Size size, double t, Color color);
}

// ── Shared helpers ────────────────────────────────────────────────────────────

void _lbl(Canvas c, String text, Offset o, Color col, double sz,
    {FontWeight weight = FontWeight.bold}) {
  (TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(color: col, fontSize: sz, fontWeight: weight)),
      textDirection: TextDirection.ltr)
    ..layout())
      .paint(c, o);
}

void _pbar(Canvas c, Size size, double t, Color color) {
  final w = size.width - 40;
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(20, size.height - 8, w, 3),
          const Radius.circular(2)),
      Paint()..color = color.withValues(alpha: 0.15));
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(20, size.height - 8, w * t, 3),
          const Radius.circular(2)),
      Paint()..color = color.withValues(alpha: 0.85));
}

// ── TOURNIQUET ────────────────────────────────────────────────────────────────

class _TourniquetPainter extends _MedicalPainter {
  @override
  void paintAnimated(Canvas canvas, Size size, double t, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 10;

    // Limb
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 190, height: 46),
          const Radius.circular(23)),
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF8D6E63), const Color(0xFF5D4037),
              const Color(0xFF8D6E63)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(
            Rect.fromCenter(center: Offset(cx, cy), width: 190, height: 46)),
    );
    // Limb highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy - 10), width: 170, height: 10),
          const Radius.circular(5)),
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );

    // Wound (right side)
    final woundX = cx + 58.0;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(woundX, cy), width: 20, height: 9),
      Paint()..color = const Color(0xFFB71C1C),
    );
    // Blood drop (disappears as t increases)
    if (t < 0.55) {
      final dropPhase = (t * 4) % 1.0;
      final dropY = cy + 22 + dropPhase * 22;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(woundX, dropY), width: 5, height: 7),
        Paint()
          ..color = const Color(0xFFE53935)
              .withValues(alpha: (1 - dropPhase) * (1 - t * 1.8)),
      );
    }

    // Band slides into position (phase 0→0.4)
    final bandPhase = (t / 0.45).clamp(0.0, 1.0);
    final bandX = woundX + (cx + 12 - woundX) * bandPhase;
    // Band body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(bandX, cy), width: 22 + bandPhase * 4, height: 56),
          const Radius.circular(5)),
      Paint()..color = const Color(0xFF2E7D32),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(bandX - 5, cy), width: 7, height: 50),
          const Radius.circular(3)),
      Paint()..color = Colors.white.withValues(alpha: 0.09),
    );

    // "5-7cm" label
    _lbl(canvas, '5-7cm', Offset(bandX - 16, cy - 50), color, 9);

    // Windlass rotates (phase 0.45→1.0)
    final windPhase = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    final angle = windPhase * math.pi * 2.8;
    const rLen = 15.0;
    final rc = Offset(bandX, cy - 3);
    // Shadow
    canvas.drawLine(
      Offset(rc.dx + rLen * math.cos(angle - math.pi / 2) + 1,
          rc.dy + rLen * math.sin(angle - math.pi / 2) + 1),
      Offset(rc.dx + rLen * math.cos(angle + math.pi / 2) + 1,
          rc.dy + rLen * math.sin(angle + math.pi / 2) + 1),
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    // Rod
    canvas.drawLine(
      Offset(rc.dx + rLen * math.cos(angle - math.pi / 2),
          rc.dy + rLen * math.sin(angle - math.pi / 2)),
      Offset(rc.dx + rLen * math.cos(angle + math.pi / 2),
          rc.dy + rLen * math.sin(angle + math.pi / 2)),
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(rc, 5, Paint()..color = const Color(0xFFFFC107));

    // Pulse dot (slows with t)
    final beatFreq = 6.0 - t * 4.0;
    final beat = math.sin(t * math.pi * beatFreq).abs();
    final pulseR = 4.0 + beat * 4.0;
    final pulseAlpha =
        t < 0.5 ? 0.85 : 0.85 * (1 - (t - 0.5) / 0.5).clamp(0.0, 1.0);
    canvas.drawCircle(Offset(cx - 68, cy - 16), pulseR,
        Paint()..color = const Color(0xFFE53935).withValues(alpha: pulseAlpha));
    _lbl(canvas, '❤', Offset(cx - 75, cy - 28),
        const Color(0xFFE53935).withValues(alpha: pulseAlpha), 10);

    // Timer
    final mm = (t * 2.5).floor();
    final ss = ((t * 150) % 60).floor();
    _lbl(canvas, '⏱ 0$mm:${ss.toString().padLeft(2, '0')}',
        Offset(cx + 30, cy - 50), color, 10);

    // Done label
    if (t > 0.85) {
      final alpha = ((t - 0.85) / 0.15).clamp(0.0, 1.0);
      _lbl(canvas, '✓ Kanama durdu',
          Offset(cx - 44, cy + 36),
          const Color(0xFF43A047).withValues(alpha: alpha), 11);
    }

    _pbar(canvas, size, t, color);
  }
}

// ── CPR ───────────────────────────────────────────────────────────────────────

class _CPRPainter extends _MedicalPainter {
  @override
  void paintAnimated(Canvas canvas, Size size, double t, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 12;

    // Ground line
    canvas.drawLine(Offset(20, cy + 28), Offset(size.width - 20, cy + 28),
        Paint()..color = Colors.white.withValues(alpha: 0.06)..strokeWidth = 1);

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 130, height: 36),
          const Radius.circular(18)),
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF546E7A), const Color(0xFF37474F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(
            Rect.fromCenter(center: Offset(cx, cy), width: 130, height: 36)),
    );

    // Head
    canvas.drawCircle(Offset(cx - 79, cy), 17,
        Paint()..color = const Color(0xFF6D4C41));
    canvas.drawCircle(Offset(cx - 83, cy - 5), 5,
        Paint()..color = Colors.white.withValues(alpha: 0.07));

    // Sternum target
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + 8, cy), width: 28, height: 18),
        Paint()..color = color.withValues(alpha: 0.18));

    // Compression
    final beat = math.sin(t * math.pi * 5.5).clamp(-1.0, 1.0);
    final depth = beat > 0 ? beat * 11 : 0.0;
    final handY = cy - 12 - depth;

    // Hand shadows
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(cx + 9, handY - 2 + 2), width: 34, height: 20),
          const Radius.circular(5)),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    // Lower hand
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(cx + 8, handY - 2), width: 34, height: 20),
          const Radius.circular(5)),
      Paint()..color = const Color(0xFF8D6E63),
    );
    // Upper hand
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(cx + 8, handY - 20), width: 34, height: 20),
          const Radius.circular(5)),
      Paint()..color = const Color(0xFF795548),
    );
    // Arms
    canvas.drawLine(Offset(cx + 8, handY - 29), Offset(cx + 8, handY - 54),
        Paint()
          ..color = const Color(0xFF8D6E63)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke);

    // Depth indicator
    if (depth > 0.5) {
      final depthCm = (depth * 0.55).toStringAsFixed(1);
      canvas.drawLine(
          Offset(cx + 50, cy - 12),
          Offset(cx + 50, cy - 12 + depth),
          Paint()..color = color..strokeWidth = 1.5..style = PaintingStyle.stroke);
      _lbl(canvas, '$depthCm cm', Offset(cx + 53, cy - 14), color, 9);
    }

    // EKG line
    final ekgPath = Path()..moveTo(18, cy - 54);
    for (var i = 0; i < 90; i++) {
      final x = 18.0 + i * 1.9;
      double y = cy - 54;
      final mod = i % 14;
      if (mod == 5) y -= 13;
      else if (mod == 6) y += 8;
      else if (mod == 7) y -= 18;
      else if (mod == 8) y -= 3;
      ekgPath.lineTo(x, y);
    }
    canvas.drawPath(
        ekgPath,
        Paint()
          ..color = const Color(0xFF43A047).withValues(alpha: 0.65)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke);

    // BPM
    final bpm = 100 + (math.sin(t * math.pi * 0.5).abs() * 18).toInt();
    _lbl(canvas, '$bpm/min', Offset(18, cy - 66),
        const Color(0xFFFFB300), 10);

    // 30:2 cycle indicator
    final cycle = (t * 4.5) % 1.0;
    final isBreath = cycle > 0.87;
    _lbl(
        canvas,
        isBreath
            ? '💨 2 Nefes'
            : '👐 ${(cycle / 0.87 * 30).toInt()} / 30',
        Offset(cx - 40, cy + 40),
        isBreath ? const Color(0xFF1E88E5) : color,
        10);

    _pbar(canvas, size, t, color);
  }
}

// ── HEIMLICH ──────────────────────────────────────────────────────────────────

class _HeimlichPainter extends _MedicalPainter {
  @override
  void paintAnimated(Canvas canvas, Size size, double t, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 5;

    // Victim body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 52, height: 94),
          const Radius.circular(26)),
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF546E7A), const Color(0xFF37474F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(
            Rect.fromCenter(center: Offset(cx, cy), width: 52, height: 94)),
    );
    // Head
    canvas.drawCircle(Offset(cx, cy - 59), 18,
        Paint()..color = const Color(0xFF6D4C41));

    // Squeeze animation
    final sq = math.sin(t * math.pi * 1.6).abs();
    final armY = cy + 10 - sq * 18;
    final ai = 34.0 - sq * 9;

    // Rescuer arms
    final armPaint = Paint()..color = const Color(0xFF8D6E63);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - ai, armY), width: 28, height: 17),
        armPaint);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + ai, armY), width: 28, height: 17),
        armPaint);

    // Fist at navel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, armY + 1), width: 20, height: 14),
          const Radius.circular(7)),
      Paint()..color = const Color(0xFF795548),
    );

    // Direction arrows
    final arrowA = sq;
    final arP = Paint()
      ..color = color.withValues(alpha: arrowA)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Left →
    canvas.drawLine(Offset(cx - ai - 14, armY), Offset(cx - ai - 1, armY), arP);
    canvas.drawLine(Offset(cx - ai - 7, armY - 5), Offset(cx - ai - 1, armY), arP);
    canvas.drawLine(Offset(cx - ai - 7, armY + 5), Offset(cx - ai - 1, armY), arP);
    // Right ←
    canvas.drawLine(Offset(cx + ai + 14, armY), Offset(cx + ai + 1, armY), arP);
    canvas.drawLine(Offset(cx + ai + 7, armY - 5), Offset(cx + ai + 1, armY), arP);
    canvas.drawLine(Offset(cx + ai + 7, armY + 5), Offset(cx + ai + 1, armY), arP);
    // Up ↑
    final upP = Paint()
      ..color = const Color(0xFFFFB300).withValues(alpha: arrowA * 0.9)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, armY + 7), Offset(cx, armY - 20), upP);
    canvas.drawLine(Offset(cx - 6, armY - 12), Offset(cx, armY - 20), upP);
    canvas.drawLine(Offset(cx + 6, armY - 12), Offset(cx, armY - 20), upP);

    // Object ejection
    if (sq > 0.62) {
      final op = (sq - 0.62) / 0.38;
      final objY = cy - 68 - op * 28;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, objY), width: 13, height: 13),
            const Radius.circular(3)),
        Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 1 - op * 0.2),
      );
      for (var i = 1; i <= 3; i++) {
        canvas.drawLine(
          Offset(cx - 6, objY + 4 + i * 5),
          Offset(cx + 6, objY + 4 + i * 5),
          Paint()
            ..color = const Color(0xFFFFD54F)
                .withValues(alpha: (1 - op) * 0.5 / i)
            ..strokeWidth = 1.5,
        );
      }
    }

    // Thrust counter
    final pushN = (t * 7).floor().clamp(0, 5);
    _lbl(canvas, '${pushN + 1} / 5 ${color == const Color(0xFF7E57C2) ? "İtiş" : "Thrusts"}',
        Offset(cx - 28, cy + 55), color, 10);

    _pbar(canvas, size, t, color);
  }
}

// ── RECOVERY ──────────────────────────────────────────────────────────────────

class _RecoveryPainter extends _MedicalPainter {
  @override
  void paintAnimated(Canvas canvas, Size size, double t, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 8;

    // 4 phases
    final p1 = (t / 0.25).clamp(0.0, 1.0); // arm extends
    final p2 = ((t - 0.25) / 0.25).clamp(0.0, 1.0); // knee bends
    final p3 = ((t - 0.5) / 0.35).clamp(0.0, 1.0); // body rolls
    final p4 = ((t - 0.85) / 0.15).clamp(0.0, 1.0); // head tilts

    // Phase labels
    final phases = ['1 Kol uzat', '2 Dizi bük', '3 Yan döndür', '4 Baş eğ'];
    final cur = t < 0.25 ? 0 : t < 0.5 ? 1 : t < 0.85 ? 2 : 3;
    for (var i = 0; i < phases.length; i++) {
      final done = i < cur;
      final active = i == cur;
      _lbl(canvas, done ? '✓ ${phases[i]}' : phases[i],
          Offset(10, 12.0 + i * 16),
          done
              ? const Color(0xFF43A047)
              : active
                  ? color
                  : Colors.white24,
          done ? 8.5 : active ? 9.5 : 8,
          weight: active ? FontWeight.bold : FontWeight.normal);
    }

    // Body rolls with p3
    canvas.save();
    canvas.translate(cx + 6, cy + 4);
    canvas.rotate(p3 * 0.72);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 110, height: 30),
          const Radius.circular(15)),
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF546E7A), const Color(0xFF37474F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(-55, -15, 110, 30)),
    );
    canvas.restore();

    // Head
    final hx = cx - 60 + p3 * 7;
    final hy = cy + 4 - p3 * 12;
    canvas.save();
    canvas.translate(hx, hy);
    canvas.rotate(-p4 * 0.28);
    canvas.drawCircle(Offset.zero, 16, Paint()..color = const Color(0xFF6D4C41));
    // Mouth (airway open)
    if (p4 > 0.5) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(4, 5), width: 8, height: 5),
          Paint()
            ..color = const Color(0xFFE53935)
                .withValues(alpha: (p4 - 0.5) * 2));
    }
    canvas.restore();

    // Arm (p1: L-shape)
    canvas.save();
    canvas.translate(cx - 12, cy + 4);
    canvas.rotate(-math.pi / 2 * p1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(-7, -28, 14, 32), const Radius.circular(7)),
      Paint()
        ..color = const Color(0xFF8D6E63).withValues(alpha: 0.55 + p1 * 0.45),
    );
    canvas.restore();

    // Knee (p2: bends forward)
    canvas.save();
    canvas.translate(cx + 40 + p3 * 14, cy + 4 + p3 * 16);
    canvas.rotate(p2 * math.pi / 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, 20), width: 18, height: 38),
          const Radius.circular(9)),
      Paint()..color = const Color(0xFF546E7A),
    );
    canvas.restore();

    // Airway indicator
    if (p4 > 0.3) {
      final alpha = ((p4 - 0.3) / 0.7).clamp(0.0, 1.0);
      final aP = Paint()
        ..color = const Color(0xFF43A047).withValues(alpha: alpha)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
          Offset(hx - 2, hy - 24), Offset(hx + 6, hy - 42), aP);
      _lbl(canvas, '✓ Airway', Offset(hx + 8, hy - 50),
          const Color(0xFF43A047).withValues(alpha: alpha), 9);
    }

    _pbar(canvas, size, t, color);
  }
}

// ── SPLINT ────────────────────────────────────────────────────────────────────

class _SplintPainter extends _MedicalPainter {
  @override
  void paintAnimated(Canvas canvas, Size size, double t, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 5;

    // Fracture line fades as splint is applied
    final fractureAlpha = (1 - t * 2.2).clamp(0.0, 1.0);

    // Limb
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 28, height: 108),
          const Radius.circular(14)),
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF8D6E63), const Color(0xFF5D4037)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(
            Rect.fromCenter(center: Offset(cx, cy), width: 28, height: 108)),
    );

    // Fracture
    if (fractureAlpha > 0) {
      canvas.drawLine(Offset(cx - 14, cy + 6), Offset(cx + 14, cy + 13),
          Paint()
            ..color = const Color(0xFFE53935).withValues(alpha: fractureAlpha)
            ..strokeWidth = 2.2);
      canvas.drawLine(Offset(cx - 10, cy + 13), Offset(cx + 12, cy + 7),
          Paint()
            ..color = const Color(0xFFE53935).withValues(alpha: fractureAlpha * 0.5)
            ..strokeWidth = 1.2);
    }

    // Plank boards (appear in phase 0→0.25)
    final plankA = (t / 0.25).clamp(0.0, 1.0);
    for (final dx in [-26.0, 26.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx + dx, cy + 2), width: 14, height: 116),
            const Radius.circular(4)),
        Paint()..color = const Color(0xFF8D6E63).withValues(alpha: plankA),
      );
      // Wood grain
      for (var i = -44.0; i < 54; i += 12) {
        canvas.drawLine(
          Offset(cx + dx - 5, cy + i),
          Offset(cx + dx + 5, cy + i),
          Paint()
            ..color = Colors.black.withValues(alpha: plankA * 0.14)
            ..strokeWidth = 0.6,
        );
      }
    }

    // Bandages (3 appear sequentially)
    final bandYs = [cy - 36.0, cy + 2.0, cy + 38.0];
    for (var i = 0; i < bandYs.length; i++) {
      final op = ((t - (0.25 + i * 0.22)) / 0.2).clamp(0.0, 1.0);
      if (op > 0) {
        // Wrap effect: width grows
        final bw = 12 + op * 62;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(cx, bandYs[i]), width: bw, height: 13),
              const Radius.circular(6)),
          Paint()
            ..color = const Color(0xFFFFF9C4).withValues(alpha: op * 0.88),
        );
        // Thread lines
        for (var j = -28; j < 32; j += 7) {
          final lx = cx + j * op;
          if (lx > cx - bw / 2 + 3 && lx < cx + bw / 2 - 3) {
            canvas.drawLine(
              Offset(lx, bandYs[i] - 5),
              Offset(lx, bandYs[i] + 5),
              Paint()
                ..color = const Color(0xFFFFD54F)
                    .withValues(alpha: op * 0.28)
                ..strokeWidth = 0.8,
            );
          }
        }
        // Number badge
        if (op > 0.6) {
          _lbl(canvas, '${i + 1}',
              Offset(cx + 38, bandYs[i] - 6),
              const Color(0xFFFFB300).withValues(alpha: op), 9);
        }
      }
    }

    // Circulation check (finger tip at bottom)
    if (t > 0.88) {
      final alpha = ((t - 0.88) / 0.12).clamp(0.0, 1.0);
      final cc = t < 0.95
          ? const Color(0xFF43A047)
          : const Color(0xFFE53935);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy + 62), width: 18, height: 22),
        Paint()..color = cc.withValues(alpha: alpha * 0.85),
      );
      _lbl(canvas, t < 0.95 ? '✓ Circ OK' : '⚠ Too tight',
          Offset(cx - 30, cy + 74), cc.withValues(alpha: alpha), 9);
    }

    // 1-finger test label
    if (t > 0.6 && t < 0.88) {
      final alpha = math.sin((t - 0.6) / 0.28 * math.pi).abs();
      _lbl(canvas, '← 1 parmak testi →', Offset(cx - 56, cy - 62),
          color.withValues(alpha: alpha * 0.9), 9);
    }

    _pbar(canvas, size, t, color);
  }
}
