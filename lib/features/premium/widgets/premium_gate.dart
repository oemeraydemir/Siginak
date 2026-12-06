import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/premium_provider.dart';
import '../screens/premium_screen.dart';

/// Wrap any Pro-only widget with this.
/// Free users see a "Pro" badge and tapping opens the paywall.
class PremiumGate extends StatelessWidget {
  final Widget child;
  final bool showBadge;

  const PremiumGate({
    super.key,
    required this.child,
    this.showBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<PremiumProvider>().isPro;
    if (isPro) return child;

    return Stack(
      children: [
        Opacity(opacity: 0.45, child: child),
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PremiumScreen())),
            child: Container(color: Colors.transparent),
          ),
        ),
        if (showBadge)
          Positioned(
            top: 6,
            right: 6,
            child: _ProBadge(),
          ),
      ],
    );
  }
}

class _ProBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB300),
          borderRadius: BorderRadius.circular(5),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, size: 10, color: Colors.black87),
            SizedBox(width: 3),
            Text('PRO',
                style: TextStyle(
                    color: Colors.black87,
                    fontSize: 9,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

/// Inline Pro badge for list tiles / cards
class ProBadgeInline extends StatelessWidget {
  const ProBadgeInline({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB300).withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
              color: const Color(0xFFFFB300).withValues(alpha: 0.5)),
        ),
        child: const Text('PRO',
            style: TextStyle(
                color: Color(0xFFFFB300),
                fontSize: 9,
                fontWeight: FontWeight.bold)),
      );
}

/// Shows Pro paywall if not Pro, otherwise runs [action]
void requirePro(BuildContext context, VoidCallback action) {
  final isPro = context.read<PremiumProvider>().isPro;
  if (isPro) {
    action();
  } else {
    Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PremiumScreen()));
  }
}
