import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../data/disaster_repository.dart';
import '../models/disaster_protocol.dart';

class DisasterScreen extends StatefulWidget {
  const DisasterScreen({super.key});

  @override
  State<DisasterScreen> createState() => _DisasterScreenState();
}

class _DisasterScreenState extends State<DisasterScreen> {
  final _repo = DisasterRepository();
  List<DisasterProtocol>? _protocols;
  DisasterProtocol? _selected;

  String? _loadedLang;

  String _t(String tr, String en, String de) =>
      _loadedLang == 'tr' ? tr : (_loadedLang == 'de' ? de : en);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    if (lang != _loadedLang) {
      _loadedLang = lang;
      _repo.loadProtocols(lang).then((list) {
        if (!mounted) return;
        setState(() {
          _protocols = list;
          if (_selected != null) {
            final id = _selected!.id;
            _selected = list.where((p) => p.id == id).firstOrNull;
          }
        });
      });
    }
  }

  static IconData _iconFor(String icon) {
    switch (icon) {
      case 'earthquake':
        return Icons.terrain;
      case 'water':
        return Icons.water;
      case 'fire':
        return Icons.local_fire_department;
      case 'shield':
        return Icons.shield;
      case 'warning':
        return Icons.warning_amber;
      case 'snow':
        return Icons.ac_unit;
      default:
        return Icons.info_outline;
    }
  }

  static Color _colorFor(String color) {
    switch (color) {
      case 'orange':
        return const Color(0xFFFF7043);
      case 'blue':
        return const Color(0xFF1E88E5);
      case 'red':
        return const Color(0xFFE53935);
      case 'grey':
        return const Color(0xFF9E9E9E);
      case 'yellow':
        return const Color(0xFFFFB300);
      case 'lightblue':
        return const Color(0xFF00ACC1);
      default:
        return const Color(0xFFE53935);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(_selected?.title ??
            _t('Afet Protokolleri', 'Disaster Protocols', 'Katastrophenschutz')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selected != null) {
              setState(() => _selected = null);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: _protocols == null
          ? Center(child: CircularProgressIndicator(color: tp.primary))
          : _protocols!.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _t('İçerik yüklenemedi. Uygulamayı yeniden başlatın. Acil durumda 112\'yi arayın.',
                          'Content could not be loaded. Restart the app. In an emergency call 112 / 911.',
                          'Inhalt konnte nicht geladen werden. Starten Sie die App neu. Im Notfall 112 / 911 anrufen.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tp.textSecondary, fontSize: 16),
                    ),
                  ),
                )
              : _selected == null
              ? _buildGrid(tp)
              : _buildDetail(tp),
    );
  }

  Widget _buildGrid(ThemeProvider tp) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: tp.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tp.border),
          ),
          child: Row(children: [
            Icon(Icons.offline_bolt, color: tp.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _t('Tüm protokoller cihazda saklanır; internet gerekmez. Bu bilgiler genel rehberliktir, resmî talimatların yerine geçmez.',
                    'All protocols are stored on your device; no internet needed. This is general guidance and does not replace official instructions.',
                    'Alle Protokolle sind auf dem Gerät gespeichert; kein Internet nötig. Dies ist allgemeine Orientierung und ersetzt keine amtlichen Anweisungen.'),
                style: TextStyle(color: tp.textSecondary, fontSize: 13),
              ),
            ),
          ]),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemCount: _protocols!.length,
          itemBuilder: (_, i) {
            final p = _protocols![i];
            final color = _colorFor(p.color);
            final icon = _iconFor(p.icon);
            return _ProtocolCard(
              tp: tp,
              title: p.title,
              icon: icon,
              color: color,
              phaseLabel: _t('${p.phases.length} aşama', '${p.phases.length} phases', '${p.phases.length} Phasen'),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selected = p);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildDetail(ThemeProvider tp) {
    final p = _selected!;
    final color = _colorFor(p.color);
    final icon = _iconFor(p.icon);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                      _t(
                          '${p.phases.length} aşama · ${p.phases.fold(0, (s, ph) => s + ph.steps.length)} adım',
                          '${p.phases.length} phases · ${p.phases.fold(0, (s, ph) => s + ph.steps.length)} steps',
                          '${p.phases.length} Phasen · ${p.phases.fold(0, (s, ph) => s + ph.steps.length)} Schritte'),
                      style: TextStyle(color: color, fontSize: 14)),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        for (var pi = 0; pi < p.phases.length; pi++) ...[
          _PhaseSection(tp: tp, phase: p.phases[pi], color: color, index: pi),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _PhaseSection extends StatefulWidget {
  final ThemeProvider tp;
  final DisasterPhase phase;
  final Color color;
  final int index;

  const _PhaseSection({
    required this.tp,
    required this.phase,
    required this.color,
    required this.index,
  });

  @override
  State<_PhaseSection> createState() => _PhaseSectionState();
}

class _PhaseSectionState extends State<_PhaseSection> {
  final Set<int> _checked = {};

  @override
  Widget build(BuildContext context) {
    final allChecked = _checked.length == widget.phase.steps.length;

    return Container(
      decoration: BoxDecoration(
        color: widget.tp.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: allChecked
              ? const Color(0xFF43A047).withValues(alpha: 0.5)
              : widget.color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Phase header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: allChecked
                  ? const Color(0xFF43A047).withValues(alpha: 0.12)
                  : widget.color.withValues(alpha: 0.1),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: allChecked ? const Color(0xFF43A047) : widget.color,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: allChecked
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : Text(
                            '${widget.index + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.phase.phase,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${_checked.length}/${widget.phase.steps.length}',
                  style: TextStyle(
                    color: allChecked
                        ? const Color(0xFF43A047)
                        : widget.tp.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Steps
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                for (var si = 0; si < widget.phase.steps.length; si++)
                  GestureDetector(
                    onTap: () => setState(() {
                      if (_checked.contains(si)) {
                        _checked.remove(si);
                      } else {
                        _checked.add(si);
                        HapticFeedback.lightImpact();
                      }
                    }),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(top: 2, right: 12),
                            decoration: BoxDecoration(
                              color: _checked.contains(si)
                                  ? const Color(0xFF43A047)
                                      .withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _checked.contains(si)
                                    ? const Color(0xFF43A047)
                                    : widget.tp.border,
                                width: 1.5,
                              ),
                            ),
                            child: _checked.contains(si)
                                ? const Icon(Icons.check,
                                    color: Color(0xFF43A047), size: 14)
                                : null,
                          ),
                          Expanded(
                            child: Text(
                              widget.phase.steps[si],
                              style: TextStyle(
                                color: _checked.contains(si)
                                    ? const Color(0xFF555555)
                                    : Colors.white,
                                fontSize: 15,
                                height: 1.5,
                                decoration: _checked.contains(si)
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtocolCard extends StatelessWidget {
  final ThemeProvider tp;
  final String title;
  final IconData icon;
  final Color color;
  final String phaseLabel;
  final VoidCallback onTap;

  const _ProtocolCard({
    required this.tp,
    required this.title,
    required this.icon,
    required this.color,
    required this.phaseLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tp.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 10),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(phaseLabel,
                  style: TextStyle(
                      color: color.withValues(alpha: 0.8), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
