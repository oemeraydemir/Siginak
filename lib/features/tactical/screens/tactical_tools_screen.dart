import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../services/morse_service.dart';

class TacticalToolsScreen extends StatefulWidget {
  const TacticalToolsScreen({super.key});

  @override
  State<TacticalToolsScreen> createState() => _TacticalToolsScreenState();
}

class _TacticalToolsScreenState extends State<TacticalToolsScreen> {
  final _morse = MorseService();

  // Tourniquet
  // Turnike: yalnızca "uygulandığından beri geçen süre" sayacı.
  // Turnike sahada GEVŞETİLMEZ; süre, sağlık ekibine bildirilmek içindir.
  static const _longDuration = Duration(hours: 2);
  Timer? _tickTimer;
  DateTime? _startTime;
  Duration _elapsed = Duration.zero;
  bool _tourniquetActive = false;

  @override
  void dispose() {
    _morse.stop(() {});
    _tickTimer?.cancel();
    super.dispose();
  }

  // ── Morse ─────────────────────────────────────────────────────────────────

  Future<void> _toggleMorse() async {
    if (_morse.isRunning) {
      _morse.stop(() => setState(() {}));
      return;
    }
    final error = await _morse.start(() => setState(() {}));
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error, style: const TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Settings',
            textColor: const Color(0xFFFFB300),
            onPressed: () {
              // openAppSettings() from permission_handler — optional UX enhancement
            },
          ),
        ),
      );
    }
  }

  // ── Tourniquet ────────────────────────────────────────────────────────────

  String _t(String tr, String en, String de) {
    final lang = context.read<LocaleProvider>().locale.languageCode;
    return lang == 'tr' ? tr : (lang == 'de' ? de : en);
  }

  void _startTimer() {
    HapticFeedback.heavyImpact();
    setState(() {
      _tourniquetActive = true;
      _startTime = DateTime.now();
      _elapsed = Duration.zero;
    });
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _startTime == null) return;
      setState(() => _elapsed = DateTime.now().difference(_startTime!));
    });
  }

  void _stopTimer() {
    _tickTimer?.cancel();
    setState(() {
      _tourniquetActive = false;
      _elapsed = Duration.zero;
      _startTime = null;
    });
  }

  String _fmt(Duration d) {
    final h = d.inHours.toString();
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(title: const Text('Tactical Tools')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Red-Light Mode
          _Card(
            tp: tp,
            icon: Icons.remove_red_eye,
            accentColor: const Color(0xFFFF1100),
            title: 'Red-Light Mode',
            subtitle: 'Night vision — switches entire UI to pure red / black.',
            trailing: Switch(
              value: tp.isRedLightMode,
              activeThumbColor: const Color(0xFFFF1100),
              onChanged: (_) => tp.toggleRedLightMode(),
            ),
          ),
          const SizedBox(height: 16),

          // Morse SOS
          _Card(
            tp: tp,
            icon: Icons.flashlight_on,
            accentColor: const Color(0xFFFFB300),
            title: 'Morse SOS',
            subtitle:
                'Flashes torch in SOS pattern ··· — — — ··· continuously.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                if (_morse.isRunning)
                  _PulsingBadge(color: const Color(0xFFFFB300)),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _toggleMorse,
                  icon: Icon(
                      _morse.isRunning ? Icons.stop : Icons.flashlight_on,
                      size: 20),
                  label: Text(
                    _morse.isRunning ? 'Stop SOS' : 'Start SOS',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _morse.isRunning
                        ? const Color(0xFF2A2A2A)
                        : const Color(0xFFFFB300),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _morse.isRunning
                      ? '⚡ Transmitting — keep screen on'
                      : 'Requires camera / flashlight permission.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _morse.isRunning
                        ? const Color(0xFFFFB300)
                        : tp.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tourniquet Timer
          _Card(
            tp: tp,
            icon: Icons.timer,
            accentColor: const Color(0xFFE53935),
            title: _t('Turnike Saati', 'Tourniquet Clock', 'Stauband-Uhr'),
            subtitle: _t(
                'Uygulama saatini ve geçen süreyi tutar. Turnike gevşetilmez.',
                'Tracks time since application. Do not loosen a tourniquet.',
                'Zeigt die Zeit seit dem Anlegen. Stauband nicht lösen.'),
            child: _tourniquetActive ? _activeTimer(tp) : _idleTimer(tp),
          ),
          const SizedBox(height: 24),
          _MorseLegend(tp: tp),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _activeTimer(ThemeProvider tp) {
    final long = _elapsed >= _longDuration;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_fmt(_elapsed),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()])),
              const SizedBox(height: 4),
              if (_startTime != null)
                Text(
                    _t('Uygulama saati: ${_clock(_startTime!)}',
                        'Applied at: ${_clock(_startTime!)}',
                        'Angelegt um: ${_clock(_startTime!)}'),
                    style: TextStyle(color: tp.textSecondary, fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _noteBox(
          color: const Color(0xFFE53935),
          bg: const Color(0xFF200000),
          text: _t(
              'Turnikeyi GEVŞETME veya çıkarma. 112\'yi ara; sağlık ekibine bu saati söyle.',
              'Do NOT loosen or remove the tourniquet. Call emergency services and tell them this time.',
              'Stauband NICHT lösen oder entfernen. Notruf wählen und diese Zeit nennen.'),
        ),
        if (long) ...[
          const SizedBox(height: 10),
          _noteBox(
            color: const Color(0xFFFFB300),
            bg: const Color(0xFF2D2000),
            text: _t(
                '2 saati geçti: sağlık ekibinin bu süreyi bildiğinden emin ol.',
                'Over 2 hours: make sure responders know how long it has been on.',
                'Über 2 Stunden: Rettungskräfte müssen die Dauer kennen.'),
          ),
        ],
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: _stopTimer,
          icon: const Icon(Icons.stop, color: Color(0xFFE53935)),
          label: Text(_t('Sayacı durdur', 'Stop clock', 'Uhr stoppen'),
              style: const TextStyle(color: Color(0xFFE53935))),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFE53935)),
            minimumSize: const Size.fromHeight(48),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _noteBox(
      {required Color color, required Color bg, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(text,
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontSize: 14, height: 1.4)),
    );
  }

  Widget _idleTimer(ThemeProvider tp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _noteBox(
          color: const Color(0xFFE53935),
          bg: const Color(0xFF200000),
          text: _t(
              'Turnike yalnızca ölümcül uzuv kanamasında kullanılır. Uyguladıktan sonra GEVŞETME; saati not al ve 112\'yi ara. Bu araç tıbbi tavsiye değildir.',
              'Use a tourniquet only for life-threatening limb bleeding. Once applied, do NOT loosen it; note the time and call emergency services. This tool is not medical advice.',
              'Stauband nur bei lebensbedrohlicher Extremitätenblutung. Danach NICHT lösen; Zeit notieren und Notruf wählen. Kein medizinischer Rat.'),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _startTimer,
          icon: const Icon(Icons.timer, size: 22),
          label: Text(
              _t('Turnike uygulandı — saati başlat',
                  'Tourniquet applied — start clock',
                  'Stauband angelegt — Uhr starten'),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE53935),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

// ── Sub-Widgets ───────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final ThemeProvider tp;
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? child;

  const _Card({
    required this.tp,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            color: tp.textSecondary,
                            fontSize: 13,
                            height: 1.4)),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _PulsingBadge extends StatefulWidget {
  final Color color;
  const _PulsingBadge({required this.color});

  @override
  State<_PulsingBadge> createState() => _PulsingBadgeState();
}

class _PulsingBadgeState extends State<_PulsingBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.25, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: _anim.value),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text('TRANSMITTING',
              style: TextStyle(
                  color: widget.color.withValues(alpha: _anim.value),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
        ],
      ),
    );
  }
}

class _MorseLegend extends StatelessWidget {
  final ThemeProvider tp;
  const _MorseLegend({required this.tp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tp.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Morse Code Reference',
              style: TextStyle(
                  color: tp.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _row('S', '· · ·', tp),
          _row('O', '— — —', tp),
          _row('SOS', '· · ·  — — —  · · ·', tp),
        ],
      ),
    );
  }

  Widget _row(String letter, String code, ThemeProvider tp) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          SizedBox(
              width: 44,
              child: Text(letter,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15))),
          Text(code,
              style:
                  TextStyle(color: tp.primary, fontSize: 18, letterSpacing: 3)),
        ]),
      );
}
