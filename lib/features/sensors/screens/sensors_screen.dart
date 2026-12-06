import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../core/providers/theme_provider.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen>
    with SingleTickerProviderStateMixin {
  double _compassHeading = 0;
  double _accX = 0, _accY = 0, _accZ = 0;
  double _totalAcc = 0;
  bool _fallDetected = false;

  final List<StreamSubscription> _subs = [];

  static const _fallThreshold = 25.0;
  static const _cardinalDirections = [
    'N',
    'NE',
    'E',
    'SE',
    'S',
    'SW',
    'W',
    'NW'
  ];

  @override
  void initState() {
    super.initState();
    _initSensors();
  }

  void _initSensors() {
    // Compass
    final compassSub = FlutterCompass.events?.listen((event) {
      if (!mounted) return;
      setState(() => _compassHeading = event.heading ?? 0);
    });
    if (compassSub != null) _subs.add(compassSub);

    // Accelerometer — fall detection
    _subs.add(accelerometerEventStream().listen((event) {
      if (!mounted) return;
      final total =
          sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      final fall = total > _fallThreshold;
      if (fall && !_fallDetected) HapticFeedback.heavyImpact();
      setState(() {
        _accX = event.x;
        _accY = event.y;
        _accZ = event.z;
        _totalAcc = total;
        _fallDetected = fall;
      });
    }));
  }

  @override
  void dispose() {
    for (final s in _subs) s.cancel();
    super.dispose();
  }

  String get _cardinalDirection {
    final h = (_compassHeading + 360) % 360;
    final idx = ((h + 22.5) / 45).floor() % 8;
    return _cardinalDirections[idx];
  }

  Color get _headingColor {
    if (_compassHeading >= -22.5 && _compassHeading <= 22.5) {
      return const Color(0xFFE53935); // North = red
    }
    return const Color(0xFF1E88E5);
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(title: const Text('Sensors & Compass')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Fall detection banner
          if (_fallDetected)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D0000),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE53935), width: 2),
              ),
              child: Row(children: [
                const Icon(Icons.warning, color: Color(0xFFE53935), size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('STRONG IMPACT / GÜÇLÜ DARBE ALGILANDI',
                          style: TextStyle(
                              color: Color(0xFFE53935),
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      Text('Acc: ${_totalAcc.toStringAsFixed(1)} m/s²',
                          style: const TextStyle(
                              color: Color(0xFFCCCCCC), fontSize: 13)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _fallDetected = false),
                  child: const Text('OK',
                      style: TextStyle(color: Color(0xFFE53935))),
                ),
              ]),
            ),

          // Compass
          _SensorCard(
            tp: tp,
            title: 'Compass / Pusula / Kompass',
            icon: Icons.explore,
            iconColor: const Color(0xFF1E88E5),
            child: Column(
              children: [
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CustomPaint(
                    painter: _CompassPainter(heading: _compassHeading, tp: tp),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _cardinalDirection,
                      style: TextStyle(
                          color: _headingColor,
                          fontSize: 36,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_compassHeading.toStringAsFixed(0)}°',
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w300),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Accelerometer
          _SensorCard(
            tp: tp,
            title: 'Accelerometer / İvmeölçer',
            icon: Icons.speed,
            iconColor: const Color(0xFF43A047),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  _AccBar(tp: tp, label: 'X', value: _accX, max: 20),
                  const SizedBox(height: 8),
                  _AccBar(tp: tp, label: 'Y', value: _accY, max: 20),
                  const SizedBox(height: 8),
                  _AccBar(tp: tp, label: 'Z', value: _accZ, max: 20),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _totalAcc > _fallThreshold
                          ? const Color(0xFF2D0000)
                          : const Color(0xFF0A1A0A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _totalAcc > _fallThreshold
                              ? Icons.warning
                              : Icons.check_circle,
                          color: _totalAcc > _fallThreshold
                              ? const Color(0xFFE53935)
                              : const Color(0xFF43A047),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Total: ${_totalAcc.toStringAsFixed(2)} m/s²',
                          style: TextStyle(
                            color: _totalAcc > _fallThreshold
                                ? const Color(0xFFE53935)
                                : const Color(0xFF43A047),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tp.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tp.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sensor Info',
                    style: TextStyle(
                        color: tp.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _InfoLine(
                    tp: tp,
                    icon: Icons.explore,
                    text:
                        'Compass uses magnetic sensor — may need calibration in some areas'),
                const SizedBox(height: 6),
                _InfoLine(
                    tp: tp,
                    icon: Icons.speed,
                    text:
                        'Impact threshold: ${_fallThreshold.toStringAsFixed(0)} m/s² (only while this screen is open; no alert is sent)'),
                const SizedBox(height: 6),
                _InfoLine(
                    tp: tp,
                    icon: Icons.offline_bolt,
                    text:
                        'All sensors work 100% offline — no GPS required for compass'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Compass painter
class _CompassPainter extends CustomPainter {
  final double heading;
  final ThemeProvider tp;

  _CompassPainter({required this.heading, required this.tp});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Background circle
    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = tp.surface
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = tp.border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);

    // Cardinal directions
    final cardinals = {'N': 0.0, 'E': 90.0, 'S': 180.0, 'W': 270.0};
    for (final entry in cardinals.entries) {
      final angle = (entry.value - heading) * pi / 180;
      final x = center.dx + (radius - 22) * sin(angle);
      final y = center.dy - (radius - 22) * cos(angle);
      final tp2 = TextPainter(
        text: TextSpan(
          text: entry.key,
          style: TextStyle(
            color: entry.key == 'N' ? const Color(0xFFE53935) : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp2.paint(canvas, Offset(x - tp2.width / 2, y - tp2.height / 2));
    }

    // Tick marks
    for (var i = 0; i < 36; i++) {
      final angle = (i * 10 - heading) * pi / 180;
      final outer = Offset(
          center.dx + radius * sin(angle), center.dy - radius * cos(angle));
      final inner = Offset(
          center.dx + (radius - (i % 9 == 0 ? 12 : 6)) * sin(angle),
          center.dy - (radius - (i % 9 == 0 ? 12 : 6)) * cos(angle));
      canvas.drawLine(
          outer,
          inner,
          Paint()
            ..color = i % 9 == 0 ? tp.primary : tp.border
            ..strokeWidth = i % 9 == 0 ? 2 : 1);
    }

    // North needle
    canvas.drawPath(
      Path()
        ..moveTo(center.dx, center.dy - radius * 0.65)
        ..lineTo(center.dx - 8, center.dy + 10)
        ..lineTo(center.dx + 8, center.dy + 10)
        ..close(),
      Paint()..color = const Color(0xFFE53935),
    );
    // South needle
    canvas.drawPath(
      Path()
        ..moveTo(center.dx, center.dy + radius * 0.65)
        ..lineTo(center.dx - 8, center.dy - 10)
        ..lineTo(center.dx + 8, center.dy - 10)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
    // Center dot
    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_CompassPainter old) => old.heading != heading;
}

// Sub-widgets
class _SensorCard extends StatelessWidget {
  final ThemeProvider tp;
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _SensorCard({
    required this.tp,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: tp.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: iconColor.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
              ]),
            ),
            child,
          ],
        ),
      );
}

class _AccBar extends StatelessWidget {
  final ThemeProvider tp;
  final String label;
  final double value, max;

  const _AccBar(
      {required this.tp,
      required this.label,
      required this.value,
      required this.max});

  @override
  Widget build(BuildContext context) {
    final normalized = (value.abs() / max).clamp(0.0, 1.0);
    final color = value.abs() > max * 0.7
        ? const Color(0xFFE53935)
        : const Color(0xFF43A047);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        SizedBox(
            width: 20,
            child: Text(label,
                style: TextStyle(color: tp.textSecondary, fontSize: 13))),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: normalized,
              minHeight: 10,
              backgroundColor: const Color(0xFF2A2A2A),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 50,
          child: Text('${value.toStringAsFixed(1)}',
              style: TextStyle(color: tp.textPrimary, fontSize: 12),
              textAlign: TextAlign.right),
        ),
      ]),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final ThemeProvider tp;
  final IconData icon;
  final String text;

  const _InfoLine({required this.tp, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tp.textSecondary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: tp.textSecondary, fontSize: 13, height: 1.4)),
          ),
        ],
      );
}
