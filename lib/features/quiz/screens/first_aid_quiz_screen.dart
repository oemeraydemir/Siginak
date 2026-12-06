import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';

class _Option {
  final String text;
  final bool correct;
  _Option(this.text, this.correct);
}

class _Question {
  final String id;
  final String prompt;
  final String explanation;
  final List<_Option> options; // karıştırılmış
  _Question(this.id, this.prompt, this.explanation, this.options);
}

enum _Phase { intro, asking, answered, result }

/// Uygulamadaki ilk yardım içeriğiyle tutarlı çoktan seçmeli sınav. Soru sırası ve
/// seçenek sırası her turda karışır. Bu sınav öğrenme amaçlıdır; sertifika veya
/// eğitim yerine geçmez.
class FirstAidQuizScreen extends StatefulWidget {
  const FirstAidQuizScreen({super.key});

  @override
  State<FirstAidQuizScreen> createState() => _FirstAidQuizScreenState();
}

class _FirstAidQuizScreenState extends State<FirstAidQuizScreen> {
  static const _roundSize = 10;
  static const _bestKey = 'quiz_best_score';

  List<Map<String, dynamic>> _raw = [];
  List<_Question> _round = [];
  final List<_Question> _missed = [];
  _Phase _phase = _Phase.intro;
  bool _loaded = false;
  bool _failed = false;
  int _index = 0;
  int _score = 0;
  int _best = -1;
  int? _picked;
  String? _lang;

  String _t(String tr, String en, String de) =>
      _lang == 'tr' ? tr : (_lang == 'de' ? de : en);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    if (_lang != lang) {
      _lang = lang;
      // Dil değişince süren tur yeni dilde yeniden başlasın.
      if (_loaded && !_failed && _phase != _Phase.intro) {
        _phase = _Phase.intro;
      }
    }
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/first_aid_quiz.json');
      final list = (jsonDecode(raw)['questions'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _raw = list;
        _best = prefs.getInt(_bestKey) ?? -1;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loaded = true;
      });
    }
  }

  String _pick(Map<String, dynamic> j, String field) =>
      (j['${field}_$_lang'] ?? j['${field}_en']) as String;

  void _start() {
    final rnd = Random();
    final shuffled = [..._raw]..shuffle(rnd);
    final lang = _lang ?? 'en';
    _round = shuffled.take(_roundSize).map((q) {
      final correct = q['correct'] as int;
      final opts = <_Option>[];
      final rawOpts = q['options'] as List<dynamic>;
      for (var i = 0; i < rawOpts.length; i++) {
        final o = rawOpts[i] as Map<String, dynamic>;
        opts.add(_Option((o[lang] ?? o['en']) as String, i == correct));
      }
      opts.shuffle(rnd);
      return _Question(q['id'] as String, _pick(q, 'q'), _pick(q, 'expl'), opts);
    }).toList();
    _missed.clear();
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
      _phase = _Phase.asking;
    });
  }

  void _answer(int i) {
    if (_phase != _Phase.asking) return;
    final q = _round[_index];
    final right = q.options[i].correct;
    HapticFeedback.lightImpact();
    setState(() {
      _picked = i;
      if (right) {
        _score++;
      } else {
        _missed.add(q);
      }
      _phase = _Phase.answered;
    });
  }

  Future<void> _next() async {
    if (_index + 1 < _round.length) {
      setState(() {
        _index++;
        _picked = null;
        _phase = _Phase.asking;
      });
      return;
    }
    if (_score > _best) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestKey, _score);
      _best = _score;
    }
    if (mounted) setState(() => _phase = _Phase.result);
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
          title: Text(_t('İlk Yardım Sınavı', 'First Aid Quiz', 'Erste-Hilfe-Quiz'))),
      body: !_loaded
          ? Center(child: CircularProgressIndicator(color: tp.primary))
          : _failed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _t('Sorular yüklenemedi. Uygulamayı yeniden başlatın.',
                          'The questions could not be loaded. Restart the app.',
                          'Die Fragen konnten nicht geladen werden. Starten Sie die App neu.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tp.textSecondary, fontSize: 16),
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: switch (_phase) {
                    _Phase.intro => _intro(tp),
                    _Phase.result => _result(tp),
                    _ => _question(tp),
                  },
                ),
    );
  }

  Widget _intro(ThemeProvider tp) {
    return ListView(children: [
      Icon(Icons.quiz, size: 64, color: tp.primary),
      const SizedBox(height: 16),
      Text(
        _t('Bilgini test et', 'Test your knowledge', 'Testen Sie Ihr Wissen'),
        textAlign: TextAlign.center,
        style: TextStyle(
            color: tp.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),
      Text(
        _t('$_roundSize rastgele soru. Her cevaptan sonra kısa bir açıklama göreceksin. Bu sınav öğrenme amaçlıdır; ilk yardım eğitiminin yerine geçmez.',
            '$_roundSize random questions. After each answer you see a short explanation. This quiz is for learning and does not replace a first aid course.',
            '$_roundSize zufällige Fragen. Nach jeder Antwort sehen Sie eine kurze Erklärung. Das Quiz dient dem Lernen und ersetzt keinen Erste-Hilfe-Kurs.'),
        textAlign: TextAlign.center,
        style: TextStyle(color: tp.textSecondary, fontSize: 14, height: 1.45),
      ),
      const SizedBox(height: 14),
      if (_best >= 0)
        Text(
          _t('En iyi sonucun: $_best / $_roundSize', 'Your best: $_best / $_roundSize',
              'Ihr Bestwert: $_best / $_roundSize'),
          textAlign: TextAlign.center,
          style: TextStyle(color: tp.primary, fontWeight: FontWeight.bold),
        ),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: _start,
        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        child: Text(_t('Başla', 'Start', 'Starten'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    ]);
  }

  Widget _question(ThemeProvider tp) {
    final q = _round[_index];
    final answered = _phase == _Phase.answered;
    const green = Color(0xFF43A047);
    const red = Color(0xFFE53935);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(
            _t('Soru ${_index + 1} / ${_round.length}',
                'Question ${_index + 1} of ${_round.length}',
                'Frage ${_index + 1} von ${_round.length}'),
            style: TextStyle(color: tp.textSecondary, fontSize: 13)),
        Text(_t('Puan: $_score', 'Score: $_score', 'Punkte: $_score'),
            style: TextStyle(color: tp.primary, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: (_index + (answered ? 1 : 0)) / _round.length,
          minHeight: 8,
          backgroundColor: const Color(0xFF2A2A2A),
          valueColor: AlwaysStoppedAnimation<Color>(tp.primary),
        ),
      ),
      const SizedBox(height: 18),
      Text(q.prompt,
          style: TextStyle(
              color: tp.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.35)),
      const SizedBox(height: 16),
      Expanded(
        child: ListView(children: [
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: answered ? null : () => _answer(i),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: !answered
                        ? tp.surface
                        : q.options[i].correct
                            ? green.withValues(alpha: 0.14)
                            : (_picked == i ? red.withValues(alpha: 0.14) : tp.surface),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: !answered
                          ? tp.border
                          : q.options[i].correct
                              ? green
                              : (_picked == i ? red : tp.border),
                      width: answered && (q.options[i].correct || _picked == i) ? 2 : 1,
                    ),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Text(q.options[i].text,
                          style: TextStyle(color: tp.textPrimary, fontSize: 15, height: 1.35)),
                    ),
                    if (answered && q.options[i].correct)
                      const Icon(Icons.check_circle, color: green),
                    if (answered && !q.options[i].correct && _picked == i)
                      const Icon(Icons.cancel, color: red),
                  ]),
                ),
              ),
            ),
          if (answered) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tp.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tp.border),
              ),
              child: Text(q.explanation,
                  style: TextStyle(color: tp.textSecondary, fontSize: 14, height: 1.45)),
            ),
          ],
        ]),
      ),
      if (answered)
        ElevatedButton(
          onPressed: _next,
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          child: Text(_index + 1 < _round.length
              ? _t('Sonraki', 'Next', 'Weiter')
              : _t('Sonucu gör', 'See result', 'Ergebnis ansehen')),
        ),
    ]);
  }

  Widget _result(ThemeProvider tp) {
    final total = _round.length;
    final msg = _score == total
        ? _t('Harika! Hepsini bildin.', 'Great! You got them all.', 'Super! Alles richtig.')
        : _score >= total * 0.7
            ? _t('İyi gidiyorsun. Yanlışlara bir göz at.',
                'Well done. Review the ones you missed.',
                'Gut gemacht. Sehen Sie sich die Fehler an.')
            : _t('Rehberleri tekrar oku ve yeniden dene.',
                'Read the guides again and try once more.',
                'Lesen Sie die Anleitungen noch einmal und versuchen Sie es erneut.');
    return ListView(children: [
      const SizedBox(height: 8),
      Text('$_score / $total',
          textAlign: TextAlign.center,
          style: TextStyle(color: tp.primary, fontSize: 48, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(msg,
          textAlign: TextAlign.center,
          style: TextStyle(color: tp.textPrimary, fontSize: 16)),
      const SizedBox(height: 20),
      if (_missed.isNotEmpty) ...[
        Text(_t('Tekrar etmen gerekenler', 'To review', 'Zum Wiederholen'),
            style: TextStyle(
                color: tp.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (final q in _missed)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tp.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tp.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(q.prompt,
                  style: TextStyle(color: tp.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(
                  '✔ ${q.options.firstWhere((o) => o.correct).text}',
                  style: const TextStyle(color: Color(0xFF43A047), fontSize: 13, height: 1.35)),
              const SizedBox(height: 4),
              Text(q.explanation,
                  style: TextStyle(color: tp.textSecondary, fontSize: 13, height: 1.4)),
            ]),
          ),
      ],
      const SizedBox(height: 10),
      ElevatedButton(
        onPressed: _start,
        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        child: Text(_t('Tekrar dene', 'Try again', 'Nochmal versuchen')),
      ),
    ]);
  }
}
