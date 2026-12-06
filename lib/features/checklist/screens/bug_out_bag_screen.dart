import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';

/// Acil çanta kontrol listesi. Ürünler `assets/data/bag_items.json` dosyasından
/// gelir (TR/EN/DE). Süresi dolabilen ürünler için son kullanma tarihi girilebilir;
/// tarihi geçmiş veya 30 gün içinde dolacak ürünler listede ve üstte uyarılır.
class BugOutBagScreen extends StatefulWidget {
  const BugOutBagScreen({super.key});

  @override
  State<BugOutBagScreen> createState() => _BugOutBagScreenState();
}

class _BugOutBagScreenState extends State<BugOutBagScreen> {
  static const _prefsKey = 'bugout_checked';
  static const _expiryKey = 'bugout_expiry'; // JSON: {itemId: 'yyyy-MM-dd'}
  static const _soonDays = 30;

  Set<String> _checked = {};
  Map<String, DateTime> _expiry = {};
  List<_Section> _sections = [];
  bool _loaded = false;
  bool _loadFailed = false;

  static const _icons = <String, IconData>{
    'water_drop': Icons.water_drop,
    'medical_services': Icons.medical_services,
    'flashlight_on': Icons.flashlight_on,
    'home': Icons.home,
    'build': Icons.build,
    'folder': Icons.folder,
    'clean_hands': Icons.clean_hands,
  };

  String get _lang => context.read<LocaleProvider>().locale.languageCode;

  String _t(String tr, String en, String de) {
    final l = _lang;
    return l == 'tr' ? tr : (l == 'de' ? de : en);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/bag_items.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final sections = (json['sections'] as List<dynamic>)
          .map((s) => _Section.fromJson(s as Map<String, dynamic>))
          .toList();

      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_prefsKey) ?? [];
      final expiry = <String, DateTime>{};
      try {
        final rawExp = prefs.getString(_expiryKey);
        if (rawExp != null) {
          (jsonDecode(rawExp) as Map<String, dynamic>).forEach((k, v) {
            final d = DateTime.tryParse(v as String);
            if (d != null) expiry[k] = d;
          });
        }
      } catch (_) {
        // Bozuk kayıt: tarihleri yok say, listeyi yine de göster.
      }
      if (!mounted) return;
      setState(() {
        _sections = sections;
        _checked = saved.toSet();
        _expiry = expiry;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loaded = true;
      });
    }
  }

  Future<void> _saveChecked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _checked.toList());
  }

  Future<void> _saveExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _expiry.map((k, v) => MapEntry(k, _isoDate(v)));
    await prefs.setString(_expiryKey, jsonEncode(map));
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _showDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return _lang == 'en' ? _isoDate(d) : '$dd.$mm.${d.year}';
  }

  Future<void> _toggle(String id) async {
    HapticFeedback.lightImpact();
    setState(() {
      if (!_checked.remove(id)) _checked.add(id);
    });
    await _saveChecked();
  }

  Future<void> _pickDate(_Item item) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry[item.id] ?? now.add(const Duration(days: 365)),
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 20),
      helpText: _t('Son kullanma tarihi', 'Expiry date', 'Ablaufdatum'),
    );
    if (picked == null || !mounted) return;
    setState(() => _expiry[item.id] = DateTime(picked.year, picked.month, picked.day));
    await _saveExpiry();
  }

  Future<void> _clearDate(String id) async {
    setState(() => _expiry.remove(id));
    await _saveExpiry();
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
            _t('Liste sıfırlansın mı?', 'Reset checklist?',
                'Liste zurücksetzen?'),
            style: const TextStyle(color: Colors.white)),
        content: Text(
            _t('Tüm işaretler temizlenir. Son kullanma tarihleri korunur.',
                'All checkmarks will be cleared. Expiry dates are kept.',
                'Alle Häkchen werden entfernt. Ablaufdaten bleiben erhalten.'),
            style: const TextStyle(color: Color(0xFF888888))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t('Vazgeç', 'Cancel', 'Abbrechen'),
                style: const TextStyle(color: Color(0xFF888888))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t('Sıfırla', 'Reset', 'Zurücksetzen'),
                style: const TextStyle(color: Color(0xFFE53935))),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _checked.clear());
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    }
  }

  int get _totalItems => _sections.fold(0, (s, sec) => s + sec.items.length);
  int get _checkedCount => _checked.length;

  /// 0 = tarih yok, 1 = geçerli, 2 = yakında dolacak, 3 = süresi dolmuş.
  int _status(String id) {
    final d = _expiry[id];
    if (d == null) return 0;
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    if (d.isBefore(day)) return 3;
    if (d.difference(day).inDays <= _soonDays) return 2;
    return 1;
  }

  int _countStatus(int s) => _sections
      .expand((sec) => sec.items)
      .where((it) => it.expires && _status(it.id) == s)
      .length;

  Widget _expiryBanner(ThemeProvider tp) {
    final expired = _countStatus(3);
    final soon = _countStatus(2);
    if (expired == 0 && soon == 0) return const SizedBox.shrink();
    final red = expired > 0;
    final color = red ? const Color(0xFFE53935) : const Color(0xFFFFB300);
    final parts = <String>[
      if (expired > 0)
        _t('$expired ürünün süresi doldu', '$expired item(s) expired',
            '$expired Artikel abgelaufen'),
      if (soon > 0)
        _t('$soon ürün $_soonDays gün içinde dolacak',
            '$soon item(s) expire within $_soonDays days',
            '$soon Artikel laufen innerhalb von $_soonDays Tagen ab'),
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(children: [
        Icon(Icons.event_busy, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
            child: Text(parts.join(' · '),
                style: TextStyle(color: color, fontSize: 13, height: 1.35))),
      ]),
    );
  }

  Widget _expiryChip(_Item item) {
    final d = _expiry[item.id];
    final st = _status(item.id);
    final color = switch (st) {
      3 => const Color(0xFFE53935),
      2 => const Color(0xFFFFB300),
      1 => const Color(0xFF43A047),
      _ => const Color(0xFF888888),
    };
    final label = d == null
        ? _t('Son kullanma tarihi ekle', 'Add expiry date',
            'Ablaufdatum hinzufügen')
        : '${st == 3 ? _t('SÜRESİ DOLDU', 'EXPIRED', 'ABGELAUFEN') : _t('SKT', 'Exp.', 'Ablauf')} ${_showDate(d)}';
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          InkWell(
            onTap: () => _pickDate(item),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withValues(alpha: 0.5)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.event, size: 13, color: color),
                const SizedBox(width: 4),
                Text(label, style: TextStyle(color: color, fontSize: 12)),
              ]),
            ),
          ),
          if (d != null)
            InkWell(
              onTap: () => _clearDate(item.id),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.close, size: 16, color: Color(0xFF888888)),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(_t('Acil Çanta', 'Emergency Bag', 'Notfallrucksack')),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: tp.textSecondary),
            onPressed: _loaded && !_loadFailed ? _reset : null,
            tooltip: _t('Tümünü sıfırla', 'Reset all', 'Alles zurücksetzen'),
          ),
        ],
      ),
      body: !_loaded
          ? Center(child: CircularProgressIndicator(color: tp.primary))
          : _loadFailed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _t('Liste yüklenemedi. Uygulamayı yeniden başlatın.',
                          'The list could not be loaded. Restart the app.',
                          'Die Liste konnte nicht geladen werden. Starten Sie die App neu.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tp.textSecondary, fontSize: 16),
                    ),
                  ),
                )
              : Column(children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: tp.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tp.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                _t('Çanta Hazırlığı', 'Bag Readiness',
                                    'Rucksack-Bereitschaft'),
                                style: TextStyle(
                                    color: tp.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            Text('$_checkedCount / $_totalItems',
                                style: TextStyle(
                                    color: tp.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: _totalItems > 0
                                ? _checkedCount / _totalItems
                                : 0,
                            minHeight: 10,
                            backgroundColor: const Color(0xFF2A2A2A),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _checkedCount == _totalItems
                                  ? const Color(0xFF43A047)
                                  : tp.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _checkedCount == _totalItems
                              ? _t('✅ Çantan tamamen hazır!',
                                  '✅ Your bag is fully ready!',
                                  '✅ Ihr Rucksack ist komplett!')
                              : _t(
                                  '${_totalItems - _checkedCount} ürün kaldı — işaretlemek için dokun.',
                                  '${_totalItems - _checkedCount} items remaining — tap to check off.',
                                  'Noch ${_totalItems - _checkedCount} Artikel — zum Abhaken antippen.'),
                          style:
                              TextStyle(color: tp.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  _expiryBanner(tp),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: _sections.map((section) {
                        final sectionChecked = section.items
                            .where((it) => _checked.contains(it.id))
                            .length;
                        final sectionDone =
                            sectionChecked == section.items.length;
                        final color = section.color;
                        const green = Color(0xFF43A047);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: tp.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: sectionDone
                                  ? green.withValues(alpha: 0.5)
                                  : color.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              initiallyExpanded: !sectionDone,
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: (sectionDone ? green : color)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  sectionDone ? Icons.check_circle : section.icon,
                                  color: sectionDone ? green : color,
                                  size: 22,
                                ),
                              ),
                              title: Text(section.title(lang),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                '$sectionChecked / ${section.items.length}',
                                style: TextStyle(
                                  color: sectionDone
                                      ? green
                                      : color.withValues(alpha: 0.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              iconColor: color,
                              collapsedIconColor: tp.textSecondary,
                              children: section.items.map((item) {
                                final done = _checked.contains(item.id);
                                return ListTile(
                                  contentPadding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 4),
                                  onTap: () => _toggle(item.id),
                                  leading: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: done
                                          ? green.withValues(alpha: 0.18)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: done
                                            ? green
                                            : const Color(0xFF444444),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: done
                                        ? const Icon(Icons.check,
                                            color: green, size: 15)
                                        : null,
                                  ),
                                  title: Text(
                                    item.label(lang),
                                    style: TextStyle(
                                      color: done
                                          ? const Color(0xFF777777)
                                          : Colors.white,
                                      fontSize: 14,
                                      decoration: done
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  subtitle:
                                      item.expires ? _expiryChip(item) : null,
                                );
                              }).toList(),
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

String _pick(Map<String, dynamic> j, String field, String lang) =>
    (j['${field}_$lang'] ?? j['${field}_en']) as String;

class _Section {
  final String id;
  final IconData icon;
  final Color color;
  final Map<String, dynamic> _raw;
  final List<_Item> items;

  _Section(this.id, this.icon, this.color, this._raw, this.items);

  String title(String lang) => _pick(_raw, 'title', lang);

  factory _Section.fromJson(Map<String, dynamic> j) => _Section(
        j['id'] as String,
        _BugOutBagScreenState._icons[j['icon']] ?? Icons.check_box,
        Color(0xFF000000 | int.parse(j['color'] as String, radix: 16)),
        j,
        (j['items'] as List<dynamic>)
            .map((i) => _Item.fromJson(i as Map<String, dynamic>))
            .toList(),
      );
}

class _Item {
  final String id;
  final bool expires;
  final Map<String, dynamic> _raw;

  _Item(this.id, this.expires, this._raw);

  String label(String lang) => _pick(_raw, 'label', lang);

  factory _Item.fromJson(Map<String, dynamic> j) =>
      _Item(j['id'] as String, j['expires'] as bool? ?? false, j);
}
