import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../data/survival_guide_repository.dart';
import '../models/guide_item.dart';

class SurvivalGuideScreen extends StatefulWidget {
  const SurvivalGuideScreen({super.key});

  @override
  State<SurvivalGuideScreen> createState() => _SurvivalGuideScreenState();
}

class _SurvivalGuideScreenState extends State<SurvivalGuideScreen> {
  final _repo = SurvivalGuideRepository();
  List<SurvivalGuideSection>? _sections;
  String _searchQuery = '';
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _repo.loadSections().then((s) {
      if (mounted) setState(() => _sections = s);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  static const _sectionIcons = <String, IconData>{
    'Su Arıtma': Icons.water_drop,
    'Water Purification': Icons.water_drop,
    'Wasserreinigung': Icons.water_drop,
    'Doğada Su Bulmak': Icons.search,
    'Finding Water in Nature': Icons.search,
    'Wasser in der Natur finden': Icons.search,
    'Barınak Yapımı': Icons.home,
    'Shelter Building': Icons.home,
    'Schutzbau': Icons.home,
    'Ateş Yakma': Icons.local_fire_department,
    'Fire Starting': Icons.local_fire_department,
    'Feuer machen': Icons.local_fire_department,
    'Yardım İçin Sinyal Verme': Icons.campaign,
    'Signaling for Help': Icons.campaign,
    'Signale für Hilfe': Icons.campaign,
  };

  static const _sectionColors = <String, Color>{
    'Su Arıtma': Color(0xFF1E88E5),
    'Water Purification': Color(0xFF1E88E5),
    'Wasserreinigung': Color(0xFF1E88E5),
    'Doğada Su Bulmak': Color(0xFF00ACC1),
    'Finding Water in Nature': Color(0xFF00ACC1),
    'Wasser in der Natur finden': Color(0xFF00ACC1),
    'Barınak Yapımı': Color(0xFF43A047),
    'Shelter Building': Color(0xFF43A047),
    'Schutzbau': Color(0xFF43A047),
    'Ateş Yakma': Color(0xFFFF7043),
    'Fire Starting': Color(0xFFFF7043),
    'Feuer machen': Color(0xFFFF7043),
    'Yardım İçin Sinyal Verme': Color(0xFFFFB300),
    'Signaling for Help': Color(0xFFFFB300),
    'Signale für Hilfe': Color(0xFFFFB300),
  };

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;

    List<SurvivalGuideSection> filtered() {
      if (_sections == null) return [];
      if (_searchQuery.isEmpty) return _sections!;
      final q = _searchQuery.toLowerCase();
      return _sections!
          .map((section) {
            if (section.title(lang).toLowerCase().contains(q)) return section;
            final matched = section.items
                .where((item) =>
                    item.method(lang).toLowerCase().contains(q) ||
                    item.steps(lang).toLowerCase().contains(q))
                .toList();
            if (matched.isNotEmpty)
              return SurvivalGuideSection(
                  titleTr: section.titleTr,
                  titleEn: section.titleEn,
                  titleDe: section.titleDe,
                  items: matched);
            return null;
          })
          .whereType<SurvivalGuideSection>()
          .toList();
    }

    final hint = lang == 'tr'
        ? 'Rehberde ara...'
        : lang == 'de'
            ? 'Ratgeber durchsuchen...'
            : 'Search guide...';
    final title = lang == 'tr'
        ? 'Hayatta Kalma Rehberi'
        : lang == 'de'
            ? 'Überlebensratgeber'
            : 'Survival Guide';

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(title: Text(title)),
      body: _sections == null
          ? Center(child: CircularProgressIndicator(color: tp.secondary))
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _ctrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(color: tp.textPrimary),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: tp.textSecondary),
                    prefixIcon: Icon(Icons.search, color: tp.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: tp.textSecondary),
                            onPressed: () {
                              _ctrl.clear();
                              setState(() => _searchQuery = '');
                            })
                        : null,
                    filled: true,
                    fillColor: tp.surface,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: filtered().map((section) {
                    final color =
                        _sectionColors[section.title('en')] ?? tp.secondary;
                    final icon =
                        _sectionIcons[section.title('en')] ?? Icons.info;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: tp.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Icon(icon, color: color, size: 22)),
                          title: Text(section.title(lang),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600)),
                          iconColor: color,
                          collapsedIconColor: tp.textSecondary,
                          children: section.items
                              .map((tip) => Container(
                                    margin: const EdgeInsets.fromLTRB(
                                        12, 0, 12, 12),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF111111),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: color.withValues(alpha: 0.2)),
                                    ),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(children: [
                                            Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                    color: color,
                                                    shape: BoxShape.circle)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: Text(tip.method(lang),
                                                    style: TextStyle(
                                                        color: color,
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.bold))),
                                          ]),
                                          const SizedBox(height: 8),
                                          Text(tip.steps(lang),
                                              style: const TextStyle(
                                                  color: Color(0xFFCCCCCC),
                                                  fontSize: 15,
                                                  height: 1.6)),
                                        ]),
                                  ))
                              .toList(),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ]),
    );
  }
}
