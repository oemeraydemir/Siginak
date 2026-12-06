import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/speech_service.dart';
import '../data/first_aid_repository.dart';
import '../models/first_aid_step.dart';

class FirstAidFlowScreen extends StatefulWidget {
  const FirstAidFlowScreen({super.key});

  @override
  State<FirstAidFlowScreen> createState() => _FirstAidFlowScreenState();
}

class _FirstAidFlowScreenState extends State<FirstAidFlowScreen> {
  final _repo = FirstAidRepository();
  List<FirstAidCategory>? _categories;
  FirstAidCategory? _selectedCategory;
  int _currentStepId = 0;
  bool _danger = false;

  // Checked actions for "Guided Action" mode
  final Set<int> _checkedItems = {};

  static const _autoReadKey = 'firstaid_autoread';
  final _speech = SpeechService();
  bool _autoRead = false;
  bool _warnedNoVoice = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _autoRead = p.getBool(_autoReadKey) ?? false);
    });
  }

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  FirstAidStep? get _currentStep {
    final cat = _selectedCategory;
    if (cat == null) return null;
    for (final s in cat.steps) {
      if (s.id == _currentStepId) return s;
    }
    return null;
  }

  Future<void> _speak(String text) async {
    final result = await _speech.speak(text, _loadedLang ?? 'en');
    if (!mounted || result == SpeechResult.ok) return;
    if (_warnedNoVoice && result == SpeechResult.languageMissing) return;
    _warnedNoVoice = true;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result == SpeechResult.languageMissing
          ? _t(
              'Bu dil için cihazda ses verisi yok. Telefon ayarlarında Metin okuma bölümünden indirebilirsiniz.',
              'No voice for this language is installed. You can download one in your phone\'s text-to-speech settings.',
              'Für diese Sprache ist keine Stimme installiert. Sie können sie in den Text-to-Speech-Einstellungen Ihres Telefons herunterladen.')
          : _t('Sesli okuma başlatılamadı.', 'Could not start reading aloud.',
              'Vorlesen konnte nicht gestartet werden.')),
    ));
  }

  void _autoSpeak() {
    if (!_autoRead) return;
    final step = _currentStep;
    if (step != null) _speak(step.instruction);
  }

  Future<void> _toggleAutoRead() async {
    setState(() => _autoRead = !_autoRead);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoReadKey, _autoRead);
    if (_autoRead) {
      _autoSpeak();
    } else {
      await _speech.stop();
    }
  }

  String? _loadedLang;

  String _t(String tr, String en, String de) =>
      _loadedLang == 'tr' ? tr : (_loadedLang == 'de' ? de : en);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    if (lang != _loadedLang) {
      _loadedLang = lang;
      _loadData(lang);
    }
  }

  Future<void> _loadData(String lang) async {
    final cats = await _repo.loadCategories(lang);
    if (!mounted) return;
    setState(() {
      _categories = cats;
      // Dil değişince açık kategori yeni dilde yeniden seçilsin.
      if (_selectedCategory != null) {
        final id = _selectedCategory!.id;
        _selectedCategory = cats.where((c) => c.id == id).firstOrNull;
      }
    });
  }

  void _selectCategory(FirstAidCategory cat) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedCategory = cat;
      _currentStepId = cat.initialStep;
      _danger = false;
      _checkedItems.clear();
    });
    _speech.stop();
    _autoSpeak();
  }

  void _handleOption(FirstAidOption option) {
    HapticFeedback.lightImpact();
    _speech.stop();
    if (option.nextStep == -1) {
      setState(() => _danger = true);
    } else {
      setState(() {
        _currentStepId = option.nextStep;
        _danger = false;
        _checkedItems.clear();
      });
      _autoSpeak();
    }
  }

  void _reset() {
    _speech.stop();
    setState(() {
      _selectedCategory = null;
      _danger = false;
      _checkedItems.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(_selectedCategory?.title ??
            _t('İlk Yardım', 'First Aid', 'Erste Hilfe')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selectedCategory != null) {
              _reset();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          if (_selectedCategory != null)
            IconButton(
              icon: Icon(_autoRead ? Icons.record_voice_over : Icons.voice_over_off,
                  color: _autoRead ? tp.primary : tp.textSecondary),
              tooltip: _t('Adımları otomatik sesli oku', 'Read steps aloud automatically',
                  'Schritte automatisch vorlesen'),
              onPressed: _toggleAutoRead,
            ),
        ],
      ),
      body: _buildBody(tp),
    );
  }

  Widget _buildBody(ThemeProvider tp) {
    if (_categories == null) {
      return Center(child: CircularProgressIndicator(color: tp.primary));
    }
    if (_categories!.isEmpty) {
      return Center(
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
      );
    }
    if (_selectedCategory == null) return _buildCategoryGrid(tp);
    if (_danger) return _buildDangerScreen(tp);
    return _buildStepFlow(tp);
  }

  Widget _buildCategoryGrid(ThemeProvider tp) {
    final icons = <String, IconData>{
      'unconscious': Icons.person_off,
      'bleeding': Icons.bloodtype,
      'burns': Icons.local_fire_department,
      'fracture': Icons.healing,
      'choking': Icons.air,
      'shock': Icons.monitor_heart,
      'poison': Icons.warning_amber,
      'heart': Icons.favorite,
      'stroke': Icons.psychology,
      'seizure': Icons.flash_on,
      'allergy': Icons.coronavirus,
    };
    final colors = <String, Color>{
      'unconscious': const Color(0xFF1E88E5),
      'bleeding': const Color(0xFFE53935),
      'burns': const Color(0xFFFF7043),
      'fracture': const Color(0xFF43A047),
      'choking': const Color(0xFF00ACC1),
      'shock': const Color(0xFFE91E63),
      'poison': const Color(0xFFFFB300),
      'heart': const Color(0xFFD81B60),
      'stroke': const Color(0xFF7E57C2),
      'seizure': const Color(0xFF5C6BC0),
      'allergy': const Color(0xFFEF6C00),
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            _t('Acil durum türünü seçin:', 'Select emergency type:',
                'Art des Notfalls wählen:'),
            style: TextStyle(color: tp.textSecondary, fontSize: 15),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.25,
          ),
          itemCount: _categories!.length,
          itemBuilder: (_, i) {
            final cat = _categories![i];
            final color = colors[cat.id] ?? tp.primary;
            final icon = icons[cat.id] ?? Icons.medical_services;
            return _CategoryCard(
              tp: tp,
              title: cat.title,
              icon: icon,
              color: color,
              onTap: () => _selectCategory(cat),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStepFlow(ThemeProvider tp) {
    final cat = _selectedCategory!;
    final step = cat.steps.firstWhere((s) => s.id == _currentStepId);
    final isDone = step.options.isEmpty;

    // Parse instruction into checklist items (sentences ending with period become checkboxes)
    final instructionLines = _parseInstructions(step.instruction);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Step badge
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: tp.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: tp.primary.withValues(alpha: 0.4)),
                ),
                child: Text(
                  _t('Adım ${step.id + 1} / ${cat.steps.length}',
                      'Step ${step.id + 1} of ${cat.steps.length}',
                      'Schritt ${step.id + 1} von ${cat.steps.length}'),
                  style: TextStyle(
                    color: tp.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: _speech,
                builder: (context, _) => OutlinedButton.icon(
                  onPressed: () => _speech.speaking
                      ? _speech.stop()
                      : _speak(step.instruction),
                  icon: Icon(_speech.speaking ? Icons.stop : Icons.volume_up,
                      size: 18),
                  label: Text(_speech.speaking
                      ? _t('Durdur', 'Stop', 'Stopp')
                      : _t('Sesli oku', 'Read aloud', 'Vorlesen')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tp.primary,
                    side: BorderSide(color: tp.primary.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isDone)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF43A047).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: Color(0xFF43A047), size: 16),
                      const SizedBox(width: 4),
                      Text(_t('Tamam', 'Done', 'Fertig'),
                          style: TextStyle(
                              color: Color(0xFF43A047), fontSize: 13)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Instruction card with interactive checklist
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: tp.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDone
                    ? const Color(0xFF43A047).withValues(alpha: 0.4)
                    : tp.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var idx = 0; idx < instructionLines.length; idx++)
                  _InstructionItem(
                    text: instructionLines[idx],
                    checked: _checkedItems.contains(idx),
                    isMultiple: instructionLines.length > 1,
                    accentColor: isDone ? const Color(0xFF43A047) : tp.primary,
                    onTap: instructionLines.length > 1
                        ? () => setState(() {
                              if (_checkedItems.contains(idx)) {
                                _checkedItems.remove(idx);
                              } else {
                                _checkedItems.add(idx);
                              }
                            })
                        : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          if (isDone) ...[
            const Icon(Icons.check_circle, color: Color(0xFF43A047), size: 60),
            const SizedBox(height: 12),
            Text(
              _t('Yardım gelene kadar bu adımlara devam edin ve kişiyi izleyin.',
                  'Keep following these steps and watch the person until help arrives.',
                  'Befolgen Sie diese Schritte weiter und beobachten Sie die Person, bis Hilfe eintrifft.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Color(0xFF43A047),
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            _ActionButton(
              label: _t('← Kategorilere dön', '← Back to Categories', '← Zurück zu den Kategorien'),
              onPressed: _reset,
              color: tp.surface,
              borderColor: tp.border,
              textColor: Colors.white,
            ),
          ] else ...[
            Text(
              _t('Ne oluyor?', 'What happens?', 'Was passiert?'),
              style: TextStyle(color: tp.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 10),
            for (final opt in step.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ActionButton(
                  label: opt.text,
                  onPressed: () => _handleOption(opt),
                  color: tp.primary.withValues(alpha: 0.12),
                  borderColor: tp.primary.withValues(alpha: 0.45),
                  textColor: Colors.white,
                  icon: Icons.arrow_forward,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildDangerScreen(ThemeProvider tp) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.dangerous, color: Color(0xFFE53935), size: 80),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2D0000),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE53935), width: 2),
            ),
            child: Text(
              _t(
                  'TEHLİKE — Ortam güvenli DEĞİL.\n\n• Yaralıya yaklaşmayın.\n• Önce KENDİ güvenliğinizi sağlayın.\n• Güvenli bir yere geçin.\n• Acil yardımı arayın (112 / 911).',
                  'DANGER — Area is NOT safe.\n\n• Do NOT approach the victim.\n• Ensure YOUR safety first.\n• Move to a safe location.\n• Call emergency services (112 / 911).',
                  'GEFAHR — Die Umgebung ist NICHT sicher.\n\n• Nähern Sie sich der Person nicht.\n• Sorgen Sie zuerst für IHRE Sicherheit.\n• Gehen Sie an einen sicheren Ort.\n• Rufen Sie den Notruf (112 / 911).'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  height: 1.7),
            ),
          ),
          const SizedBox(height: 32),
          _ActionButton(
            label: _t('Kategorilere dön', 'Return to Categories', 'Zurück zu den Kategorien'),
            onPressed: _reset,
            color: const Color(0xFF1E1E1E),
            borderColor: tp.border,
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }

  List<String> _parseInstructions(String instruction) {
    // Split on '. ' or '.\n' to create individual action items
    final parts = instruction
        .split(RegExp(r'\.\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length <= 1) return [instruction];
    return parts.map((p) => p.endsWith('.') ? p : '$p.').toList();
  }
}

// ── Sub-Widgets ───────────────────────────────────────────────────────────────

class _InstructionItem extends StatelessWidget {
  final String text;
  final bool checked;
  final bool isMultiple;
  final Color accentColor;
  final VoidCallback? onTap;

  const _InstructionItem({
    required this.text,
    required this.checked,
    required this.isMultiple,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isMultiple)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26,
                height: 26,
                margin: const EdgeInsets.only(top: 2, right: 12),
                decoration: BoxDecoration(
                  color: checked
                      ? accentColor.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: checked ? accentColor : const Color(0xFF444444),
                    width: 1.5,
                  ),
                ),
                child: checked
                    ? Icon(Icons.check, color: accentColor, size: 16)
                    : null,
              ),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: isMultiple && checked
                      ? const Color(0xFF666666)
                      : Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                  decoration:
                      isMultiple && checked ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final ThemeProvider tp;
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.tp,
    required this.title,
    required this.icon,
    required this.color,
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
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 34),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color borderColor;
  final Color textColor;
  final IconData? icon;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    required this.color,
    required this.borderColor,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label,
                  style: TextStyle(
                      color: textColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, color: textColor, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
