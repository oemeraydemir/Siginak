import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/theme_provider.dart';

enum _Phase { inhale, holdIn, exhale, holdOut }

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  _Phase _phase = _Phase.inhale;
  bool _running = false;

  // 4-4-4-4 Box Breathing
  static const _phaseDuration = 4;
  static const _phases = [
    _Phase.inhale,
    _Phase.holdIn,
    _Phase.exhale,
    _Phase.holdOut
  ];
  static const _cycleDuration = _phaseDuration * 4; // 16s

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _cycleDuration),
    );

    // Inhale: expand, HoldIn: stay big, Exhale: contract, HoldOut: stay small
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.35, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: _phaseDuration.toDouble(),
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: _phaseDuration.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.35)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: _phaseDuration.toDouble(),
      ),
      TweenSequenceItem(
        tween: ConstantTween(0.35),
        weight: _phaseDuration.toDouble(),
      ),
    ]).animate(_controller);

    _controller.addListener(_onTick);
    _controller.addStatusListener(_onStatus);
  }

  void _onTick() {
    final t = _controller.value;
    final segFraction = 1.0 / 4;
    final phaseIndex = (t / segFraction).floor().clamp(0, 3);
    final newPhase = _phases[phaseIndex];
    if (newPhase != _phase) {
      setState(() => _phase = newPhase);
      _triggerHaptic(newPhase);
    }
  }

  void _triggerHaptic(_Phase phase) {
    switch (phase) {
      case _Phase.inhale:
      case _Phase.exhale:
        HapticFeedback.lightImpact();
        break;
      case _Phase.holdIn:
      case _Phase.holdOut:
        HapticFeedback.mediumImpact();
        break;
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _running) {
      _controller.forward(from: 0.0);
    }
  }

  void _toggle() {
    if (_running) {
      _controller.stop();
      setState(() {
        _running = false;
        _phase = _Phase.inhale;
      });
    } else {
      setState(() => _running = true);
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  String get _phaseLabel {
    switch (_phase) {
      case _Phase.inhale:
        return 'Breathe In';
      case _Phase.holdIn:
        return 'Hold';
      case _Phase.exhale:
        return 'Breathe Out';
      case _Phase.holdOut:
        return 'Hold';
    }
  }

  String get _phaseInstruction {
    switch (_phase) {
      case _Phase.inhale:
        return 'Inhale slowly through your nose';
      case _Phase.holdIn:
        return 'Hold your breath gently';
      case _Phase.exhale:
        return 'Exhale fully through your mouth';
      case _Phase.holdOut:
        return 'Rest before next breath';
    }
  }

  Color get _phaseColor {
    switch (_phase) {
      case _Phase.inhale:
        return const Color(0xFF1E88E5);
      case _Phase.holdIn:
        return const Color(0xFF43A047);
      case _Phase.exhale:
        return const Color(0xFF7E57C2);
      case _Phase.holdOut:
        return const Color(0xFF00ACC1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(title: const Text('Psychological Support')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                'Box Breathing  4-4-4-4',
                style: TextStyle(
                  color: tp.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Used by military and emergency responders to reduce acute stress',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: tp.textSecondary, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _scaleAnim,
                    builder: (_, __) => _BreathCircle(
                      scale: _scaleAnim.value,
                      color: _phaseColor,
                      label: _running ? _phaseLabel : 'Ready',
                      instruction: _running ? _phaseInstruction : 'Press Start',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Phase indicator row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _PhaseChip(
                      label: 'In',
                      seconds: _phaseDuration,
                      active: _running && _phase == _Phase.inhale,
                      color: const Color(0xFF1E88E5)),
                  _PhaseChip(
                      label: 'Hold',
                      seconds: _phaseDuration,
                      active: _running && _phase == _Phase.holdIn,
                      color: const Color(0xFF43A047)),
                  _PhaseChip(
                      label: 'Out',
                      seconds: _phaseDuration,
                      active: _running && _phase == _Phase.exhale,
                      color: const Color(0xFF7E57C2)),
                  _PhaseChip(
                      label: 'Hold',
                      seconds: _phaseDuration,
                      active: _running && _phase == _Phase.holdOut,
                      color: const Color(0xFF00ACC1)),
                ],
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: _toggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _running ? tp.surface : const Color(0xFF1E88E5),
                    borderRadius: BorderRadius.circular(16),
                    border: _running ? Border.all(color: tp.border) : null,
                  ),
                  child: Center(
                    child: Text(
                      _running ? 'Stop' : 'Start',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreathCircle extends StatelessWidget {
  final double scale;
  final Color color;
  final String label;
  final String instruction;

  const _BreathCircle({
    required this.scale,
    required this.color,
    required this.label,
    required this.instruction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(240, 240),
          painter: _CirclePainter(scale: scale, color: color),
        ),
        const SizedBox(height: 24),
        Text(
          label,
          style: TextStyle(
              color: color, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          instruction,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF888888), fontSize: 15),
        ),
      ],
    );
  }
}

class _CirclePainter extends CustomPainter {
  final double scale;
  final Color color;

  _CirclePainter({required this.scale, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;

    for (var i = 3; i > 0; i--) {
      canvas.drawCircle(
        center,
        maxR * scale * (1 + i * 0.07),
        Paint()
          ..color = color.withValues(alpha: 0.05 / i)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawCircle(
        center,
        maxR * scale,
        Paint()
          ..color = color.withValues(alpha: 0.15)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        center,
        maxR * scale,
        Paint()
          ..color = color.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
    canvas.drawCircle(
        center,
        maxR * scale * 0.28,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_CirclePainter old) =>
      old.scale != scale || old.color != color;
}

class _PhaseChip extends StatelessWidget {
  final String label;
  final int seconds;
  final bool active;
  final Color color;

  const _PhaseChip({
    required this.label,
    required this.seconds,
    required this.active,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.2) : const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? color : const Color(0xFF2A2A2A),
          width: active ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            '${seconds}s',
            style: TextStyle(
              color: active ? color : const Color(0xFF666666),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: active
                  ? color.withValues(alpha: 0.8)
                  : const Color(0xFF555555),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
