import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../data/radio_repository.dart';
import '../models/radio_models.dart';
import '../services/online_radio_service.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});
  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _repo = RadioRepository();
  late final OnlineRadioService _radioSvc;

  List<RadioFrequency> _freqs = [];
  List<OnlineRadioStation> _stations = [];
  List<LegalFrequency> _legal = [];
  Map<String, String> _morse = {};
  Map<String, String> _phonetic = {};

  String _freqFilter = 'All';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  // Manual frequency input
  final _manualCtrl = TextEditingController();
  List<_ManualEntry> _manualEntries = [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _radioSvc = OnlineRadioService();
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
      _freqFilter = 'All';
      _load(lang);
    }
  }

  Future<void> _load(String lang) async {
    final results = await Future.wait([
      _repo.loadEmergencyFrequencies(lang),
      _repo.loadOnlineStations(lang),
      _repo.loadLegalFrequencies(),
      _repo.loadMorseCodes(),
      _repo.loadPhoneticAlphabet(),
    ]);
    if (!mounted) return;
    setState(() {
      _freqs = results[0] as List<RadioFrequency>;
      _stations = results[1] as List<OnlineRadioStation>;
      _legal = results[2] as List<LegalFrequency>;
      _morse = results[3] as Map<String, String>;
      _phonetic = results[4] as Map<String, String>;
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _radioSvc.dispose();
    _searchCtrl.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  List<String> get _regions {
    final regions = {'All', ..._freqs.map((f) => f.region)};
    return regions.toList();
  }

  List<RadioFrequency> get _filteredFreqs {
    return _freqs.where((f) {
      final matchRegion = _freqFilter == 'All' || f.region == _freqFilter;
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          f.name.toLowerCase().contains(q) ||
          f.region.toLowerCase().contains(q) ||
          f.band.toLowerCase().contains(q) ||
          f.formattedFrequency.contains(q);
      return matchRegion && matchSearch;
    }).toList();
  }

  void _addManualFrequency() {
    final text = _manualCtrl.text.trim();
    if (text.isEmpty) return;
    final mhz = double.tryParse(text.replaceAll(',', '.'));
    if (mhz == null || mhz <= 0 || mhz > 3000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Enter a valid frequency in MHz (e.g. 446.00625)'),
            backgroundColor: Color(0xFF333333)),
      );
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _manualEntries.add(_ManualEntry(mhz: mhz, note: ''));
      _manualCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(_t('Radyo ve İletişim', 'Radio & Communications', 'Funk & Kommunikation')),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          labelColor: tp.primary,
          unselectedLabelColor: tp.textSecondary,
          indicatorColor: tp.primary,
          tabs: [
            Tab(text: _t('📡 Frekanslar', '📡 Frequencies', '📡 Frequenzen')),
            Tab(text: _t('🌐 Online Radyo', '🌐 Online Radio', '🌐 Online-Radio')),
            Tab(text: _t('📻 Telsiz', '📻 Walkie-Talkie', '📻 Handfunk')),
            const Tab(text: '•−• Morse'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildFrequenciesTab(tp),
          _buildOnlineRadioTab(tp),
          _buildWalkieTalkieTab(tp),
          _buildMorseTab(tp),
        ],
      ),
    );
  }

  // ── TAB 1: Emergency Frequencies ──────────────────────────────────────────

  Widget _buildFrequenciesTab(ThemeProvider tp) {
    if (_freqs.isEmpty)
      return Center(child: CircularProgressIndicator(color: tp.primary));
    return Column(
      children: [
        // Search + filter
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            style: TextStyle(color: tp.textPrimary),
            decoration: InputDecoration(
              hintText: _t('Frekans ara...', 'Search frequencies...', 'Frequenzen suchen...'),
              hintStyle: TextStyle(color: tp.textSecondary),
              prefixIcon: Icon(Icons.search, color: tp.textSecondary),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, color: tp.textSecondary),
                      onPressed: () {
                        _searchCtrl.clear();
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
        // Region filter chips
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _regions.length,
            itemBuilder: (_, i) {
              final r = _regions[i];
              final sel = _freqFilter == r;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _freqFilter = r),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                          sel ? tp.primary.withValues(alpha: 0.2) : tp.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? tp.primary : tp.border),
                    ),
                    child: Text(r,
                        style: TextStyle(
                            color: sel ? tp.primary : tp.textSecondary,
                            fontSize: 13,
                            fontWeight:
                                sel ? FontWeight.bold : FontWeight.normal)),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        // Manual frequency input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: tp.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Enter frequency (MHz) manually...',
                    hintStyle: TextStyle(
                        color: tp.textSecondary.withValues(alpha: 0.6),
                        fontSize: 14),
                    filled: true,
                    fillColor: tp.surface,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                  ),
                  onSubmitted: (_) => _addManualFrequency(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addManualFrequency,
                style: ElevatedButton.styleFrom(
                  backgroundColor: tp.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Add',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        // Freq list
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              // Manual entries
              ..._manualEntries.map((e) => _ManualFreqCard(
                  tp: tp,
                  entry: e,
                  onDelete: () => setState(() => _manualEntries.remove(e)))),
              // Database entries
              ..._filteredFreqs.map((f) => _FreqCard(tp: tp, freq: f)),
              if (_filteredFreqs.isEmpty && _manualEntries.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Center(
                      child: Text('No frequencies found',
                          style: TextStyle(
                              color: tp.textSecondary, fontSize: 16))),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ── TAB 2: Online Radio ────────────────────────────────────────────────────

  Widget _buildOnlineRadioTab(ThemeProvider tp) {
    if (_stations.isEmpty)
      return Center(child: CircularProgressIndicator(color: tp.secondary));

    return ListenableBuilder(
      listenable: _radioSvc,
      builder: (_, __) => ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF001A2D),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF1E88E5).withValues(alpha: 0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.wifi, color: Color(0xFF1E88E5), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _t('Online radyo internet gerektirir. Bunlar kamu yayıncılarının haber akışlarıdır; resmî afet uyarı sistemi değildir. Yayın adresleri değişebilir.',
                      'Online radio needs internet. These are public broadcasters\' news streams, not an official emergency alert system. Stream addresses may change.',
                      'Online-Radio braucht Internet. Dies sind Nachrichtenströme öffentlich-rechtlicher Sender, kein offizielles Warnsystem. Stream-Adressen können sich ändern.'),
                  style: const TextStyle(
                      color: Color(0xFFAAAAAA), fontSize: 12, height: 1.4),
                ),
              ),
            ]),
          ),
          // Now playing
          if (_radioSvc.current != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF001A2D),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E88E5)),
              ),
              child: Row(children: [
                if (_radioSvc.isLoading)
                  const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Color(0xFF1E88E5)))
                else
                  Icon(
                      _radioSvc.isPlaying
                          ? Icons.graphic_eq
                          : Icons.pause_circle,
                      color: const Color(0xFF1E88E5),
                      size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('NOW PLAYING',
                            style: TextStyle(
                                color: Color(0xFF1E88E5),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2)),
                        const SizedBox(height: 2),
                        Text(_radioSvc.current!.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold)),
                      ]),
                ),
                IconButton(
                  icon: const Icon(Icons.stop_circle,
                      color: Color(0xFFE53935), size: 32),
                  onPressed: _radioSvc.stop,
                ),
              ]),
            ),
          if (_radioSvc.error.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0xFF2D0000),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: const Color(0xFFE53935).withValues(alpha: 0.5))),
              child: Text(_radioSvc.error,
                  style:
                      const TextStyle(color: Color(0xFFFF6B6B), fontSize: 13)),
            ),
          ..._stations.map(
              (s) => _StationCard(tp: tp, station: s, radioSvc: _radioSvc)),
        ],
      ),
    );
  }

  // ── TAB 3: Walkie-Talkie Guide ─────────────────────────────────────────────

  Widget _buildWalkieTalkieTab(ThemeProvider tp) {
    if (_legal.isEmpty)
      return Center(child: CircularProgressIndicator(color: tp.primary));
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _SectionLabel(tp: tp, text: '✅ Legal License-Free Frequencies'),
        ..._legal.map((lf) => _LegalFreqCard(tp: tp, lf: lf)),
        const SizedBox(height: 16),
        _SectionLabel(tp: tp, text: '📋 NATO Phonetic Alphabet'),
        _PhoneticCard(tp: tp, phonetic: _phonetic),
        const SizedBox(height: 16),
        _SectionLabel(tp: tp, text: '⚠️ Radio Communication Rules'),
        _RulesCard(tp: tp),
      ],
    );
  }

  // ── TAB 4: Morse Code ─────────────────────────────────────────────────────

  Widget _buildMorseTab(ThemeProvider tp) {
    final _inputCtrl = TextEditingController();
    String _morseResult = '';

    final fullMorse = <String, String>{
      'A': '·−',
      'B': '−···',
      'C': '−·−·',
      'D': '−··',
      'E': '·',
      'F': '··−·',
      'G': '−−·',
      'H': '····',
      'I': '··',
      'J': '·−−−',
      'K': '−·−',
      'L': '·−··',
      'M': '−−',
      'N': '−·',
      'O': '−−−',
      'P': '·−−·',
      'Q': '−−·−',
      'R': '·−·',
      'S': '···',
      'T': '−',
      'U': '··−',
      'V': '···−',
      'W': '·−−',
      'X': '−··−',
      'Y': '−·−−',
      'Z': '−−··',
      '0': '−−−−−',
      '1': '·−−−−',
      '2': '··−−−',
      '3': '···−−',
      '4': '····−',
      '5': '·····',
      '6': '−····',
      '7': '−−···',
      '8': '−−−··',
      '9': '−−−−·',
      ' ': ' / ',
    };

    String textToMorse(String text) {
      return text
          .toUpperCase()
          .split('')
          .map((c) => fullMorse[c] ?? c)
          .join(' ');
    }

    return StatefulBuilder(builder: (ctx, setLocalState) {
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Converter
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tp.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tp.primary.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Text → Morse Converter',
                    style: TextStyle(
                        color: tp.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _inputCtrl,
                  style: TextStyle(color: tp.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Type text to convert...',
                    hintStyle: TextStyle(
                        color: tp.textSecondary.withValues(alpha: 0.5)),
                    filled: true,
                    fillColor: tp.background,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                  ),
                  onChanged: (v) =>
                      setLocalState(() => _morseResult = textToMorse(v)),
                ),
                if (_morseResult.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tp.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: tp.border),
                    ),
                    child: Text(_morseResult,
                        style: TextStyle(
                            color: tp.primary,
                            fontSize: 20,
                            letterSpacing: 3,
                            height: 1.6)),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: _morseResult));
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                            content: Text('Morse code copied!'),
                            backgroundColor: Color(0xFF333333),
                            duration: Duration(seconds: 1)),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy, color: tp.textSecondary, size: 16),
                        const SizedBox(width: 6),
                        Text('Copy',
                            style: TextStyle(
                                color: tp.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // SOS / emergency codes
          _SectionLabel(tp: tp, text: '🆘 Emergency Morse Codes'),
          ..._morse.entries.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: tp.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tp.border),
                ),
                child: Row(children: [
                  SizedBox(
                      width: 70,
                      child: Text(e.key,
                          style: TextStyle(
                              color: tp.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold))),
                  Expanded(
                      child: Text(e.value,
                          style: TextStyle(
                              color: tp.primary,
                              fontSize: 20,
                              letterSpacing: 3))),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: e.value));
                      HapticFeedback.lightImpact();
                    },
                    child: Icon(Icons.copy, color: tp.textSecondary, size: 18),
                  ),
                ]),
              )),
          const SizedBox(height: 16),
          // Full morse table
          _SectionLabel(tp: tp, text: '📖 Full Morse Code Table'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: tp.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tp.border)),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: fullMorse.entries
                  .where((e) => e.key != ' ')
                  .map((e) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                            color: tp.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: tp.border)),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(e.key,
                              style: TextStyle(
                                  color: tp.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                          Text(e.value,
                              style: TextStyle(
                                  color: tp.primary,
                                  fontSize: 13,
                                  letterSpacing: 2)),
                        ]),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],
      );
    });
  }
}

// ── Sub-Widgets ───────────────────────────────────────────────────────────────

class _FreqCard extends StatelessWidget {
  final ThemeProvider tp;
  final RadioFrequency freq;

  const _FreqCard({required this.tp, required this.freq});

  static const _typeColors = <String, Color>{
    'emergency': Color(0xFFE53935),
    'public_safety': Color(0xFFFF7043),
    'civilian': Color(0xFF1E88E5),
    'ham_emergency': Color(0xFF7E57C2),
    'information': Color(0xFF43A047),
  };

  @override
  Widget build(BuildContext context) {
    final color = _typeColors[freq.type] ?? const Color(0xFF888888);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 56,
            height: 44,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10)),
            child: Center(
                child: Text(freq.band,
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold))),
          ),
          title: Text(freq.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          subtitle: Row(children: [
            Text(freq.formattedFrequency,
                style: TextStyle(
                    color: color, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Text('· ${freq.region}',
                style: TextStyle(color: tp.textSecondary, fontSize: 12)),
          ]),
          trailing: GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: freq.formattedFrequency));
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('${freq.formattedFrequency} copied!'),
                    backgroundColor: const Color(0xFF333333),
                    duration: const Duration(seconds: 1)),
              );
            },
            child: const Icon(Icons.copy, color: Color(0xFF888888), size: 18),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoPill(
                        label: 'Type',
                        value: freq.type.replaceAll('_', ' ').toUpperCase(),
                        color: color),
                    const SizedBox(height: 8),
                    _InfoPill(
                        label: 'Modulation',
                        value: freq.modulation,
                        color: tp.textSecondary),
                    const SizedBox(height: 10),
                    Text(freq.description,
                        style: TextStyle(
                            color: tp.textSecondary,
                            fontSize: 13,
                            height: 1.5)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: tp.background,
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(children: [
                        Icon(Icons.radio, color: color, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text('${_t('Kullanım', 'Usage', 'Einsatz')}: ${freq.usage}',
                                style: TextStyle(
                                    color: tp.textPrimary, fontSize: 13))),
                      ]),
                    ),
                  ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualFreqCard extends StatelessWidget {
  final ThemeProvider tp;
  final _ManualEntry entry;
  final VoidCallback onDelete;

  const _ManualFreqCard(
      {required this.tp, required this.entry, required this.onDelete});

  String get _formatted {
    if (entry.mhz < 1.0) return '${(entry.mhz * 1000).toStringAsFixed(1)} kHz';
    return '${entry.mhz.toStringAsFixed(5)} MHz';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 36,
          decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.tune, color: Color(0xFFFFB300), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Manual Entry',
                style: TextStyle(color: tp.textSecondary, fontSize: 11)),
            Text(_formatted,
                style: const TextStyle(
                    color: Color(0xFFFFB300),
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
          ]),
        ),
        GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: _formatted));
            HapticFeedback.lightImpact();
          },
          child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.copy, color: Color(0xFF888888), size: 18)),
        ),
        GestureDetector(
          onTap: onDelete,
          child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.delete_outline,
                  color: Color(0xFFE53935), size: 20)),
        ),
      ]),
    );
  }
}

class _StationCard extends StatelessWidget {
  final ThemeProvider tp;
  final OnlineRadioStation station;
  final OnlineRadioService radioSvc;

  const _StationCard(
      {required this.tp, required this.station, required this.radioSvc});

  @override
  Widget build(BuildContext context) {
    final isActive = radioSvc.current?.id == station.id;
    final isPlaying = isActive && radioSvc.isPlaying;
    final isLoading = isActive && radioSvc.isLoading;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF001A2D) : tp.surface,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: isActive ? const Color(0xFF1E88E5) : tp.border),
      ),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF1E88E5)
                .withValues(alpha: isActive ? 0.25 : 0.12),
            shape: BoxShape.circle,
          ),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Color(0xFF1E88E5)))
              : Icon(isPlaying ? Icons.graphic_eq : Icons.radio,
                  color: const Color(0xFF1E88E5), size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(station.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text('${station.country} · ${station.type}',
                style: TextStyle(color: tp.textSecondary, fontSize: 12)),
            const SizedBox(height: 3),
            Text(station.description,
                style: TextStyle(
                    color: tp.textSecondary.withValues(alpha: 0.7),
                    fontSize: 12)),
            if (station.emergencyBroadcasts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.emergency,
                      color: Color(0xFFE53935), size: 12),
                  const SizedBox(width: 4),
                  const Text('Emergency broadcasts',
                      style: TextStyle(color: Color(0xFFE53935), fontSize: 11)),
                ]),
              ),
          ]),
        ),
        GestureDetector(
          onTap: () => radioSvc.play(station),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFE53935).withValues(alpha: 0.15)
                  : const Color(0xFF1E88E5).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPlaying ? Icons.stop : Icons.play_arrow,
              color:
                  isPlaying ? const Color(0xFFE53935) : const Color(0xFF1E88E5),
              size: 26,
            ),
          ),
        ),
      ]),
    );
  }
}

class _LegalFreqCard extends StatelessWidget {
  final ThemeProvider tp;
  final LegalFrequency lf;
  const _LegalFreqCard({required this.tp, required this.lf});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: const Color(0xFF43A047).withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.check_circle, color: Color(0xFF43A047), size: 20),
          const SizedBox(width: 8),
          Expanded(
              child: Text(lf.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF43A047).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(lf.licenseRequired ? 'LICENSE REQ.' : 'LICENSE FREE',
                style: TextStyle(
                    color: lf.licenseRequired
                        ? const Color(0xFFE53935)
                        : const Color(0xFF43A047),
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
        const SizedBox(height: 10),
        _InfoRow2(tp: tp, label: 'Range', value: lf.range),
        _InfoRow2(tp: tp, label: 'Channels', value: '${lf.channels}'),
        _InfoRow2(tp: tp, label: 'Max Power', value: '${lf.powerLimitMw} mW'),
        _InfoRow2(tp: tp, label: 'Coverage', value: '${lf.rangeKm} km'),
        const SizedBox(height: 8),
        Text(lf.notes,
            style: TextStyle(
                color: tp.textSecondary,
                fontSize: 13,
                height: 1.4,
                fontStyle: FontStyle.italic)),
      ]),
    );
  }
}

class _PhoneticCard extends StatelessWidget {
  final ThemeProvider tp;
  final Map<String, String> phonetic;
  const _PhoneticCard({required this.tp, required this.phonetic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: tp.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tp.border)),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: phonetic.entries
            .map((e) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                      color: tp.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tp.border)),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(e.key,
                        style: TextStyle(
                            color: tp.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                    Text(e.value,
                        style: TextStyle(color: tp.textPrimary, fontSize: 12)),
                  ]),
                ))
            .toList(),
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  final ThemeProvider tp;
  const _RulesCard({required this.tp});

  @override
  Widget build(BuildContext context) {
    const rules = [
      '✅ PMR446 walkie-talkies are legal and license-free in Europe',
      '✅ CB radio (27 MHz) is widely legal — check local regulations',
      '✅ Receiving any radio frequency is legal everywhere',
      '⚠️ Transmitting on most frequencies requires a license',
      '⚠️ Ham radio requires amateur radio license (CEPT/HAREC)',
      '❌ Never transmit on aviation or marine emergency channels unless in distress',
      '❌ Modifying PMR446 radios to boost power is illegal',
      'ℹ️ In genuine emergency, distress calls on any frequency are always legal',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tp.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rules
            .map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(r,
                      style: TextStyle(
                          color: tp.textPrimary, fontSize: 13, height: 1.4)),
                ))
            .toList(),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final ThemeProvider tp;
  final String text;
  const _SectionLabel({required this.tp, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text,
            style: TextStyle(
                color: tp.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      );
}

class _InfoPill extends StatelessWidget {
  final String label, value;
  final Color color;
  const _InfoPill(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Text('$label: ',
            style: const TextStyle(color: Color(0xFF888888), fontSize: 12)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6)),
          child: Text(value,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ]);
}

class _InfoRow2 extends StatelessWidget {
  final ThemeProvider tp;
  final String label, value;
  const _InfoRow2({required this.tp, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: TextStyle(color: tp.textSecondary, fontSize: 13))),
          Text(value,
              style: TextStyle(
                  color: tp.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ]),
      );
}

class _ManualEntry {
  final double mhz;
  final String note;
  const _ManualEntry({required this.mhz, required this.note});
}
