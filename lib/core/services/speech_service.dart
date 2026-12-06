import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum SpeechResult { ok, languageMissing, error }

/// Cihazın kendi metin okuma motorunu kullanır; internet veya hesap gerektirmez.
/// Seçilen dilde cihazda ses verisi yoksa sessizce yanlış dilde okumaz, bunu
/// çağırana bildirir.
class SpeechService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _speaking = false;

  bool get speaking => _speaking;

  static const _locales = {'tr': 'tr-TR', 'de': 'de-DE', 'en': 'en-US'};

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setSpeechRate(0.45); // acil durumda anlaşılır, biraz yavaş
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() => _set(false));
    _tts.setCancelHandler(() => _set(false));
    _tts.setErrorHandler((_) => _set(false));
    _ready = true;
  }

  void _set(bool v) {
    if (_speaking == v) return;
    _speaking = v;
    notifyListeners();
  }

  /// Okuma motorunun doğru telaffuz etmesi için sayı aralıklarını, eğik çizgiyi
  /// ve birimleri açık yazıya çevirir ("5–6 cm" → "5 ile 6 santimetre").
  static String speakable(String text, String lang) {
    final to = lang == 'tr' ? 'ile' : (lang == 'de' ? 'bis' : 'to');
    final or = lang == 'tr' ? 'ya da' : (lang == 'de' ? 'oder' : 'or');
    final cm = lang == 'tr'
        ? 'santimetre'
        : (lang == 'de' ? 'Zentimeter' : 'centimetres');
    final mg =
        lang == 'tr' ? 'miligram' : (lang == 'de' ? 'Milligramm' : 'milligrams');
    return text
        .replaceAllMapped(RegExp(r'(\d)\s*[–-]\s*(\d)'), (m) => '${m[1]} $to ${m[2]}')
        .replaceAllMapped(RegExp(r'(\d+)\s*/\s*(\d+)'), (m) => '${m[1]} $or ${m[2]}')
        .replaceAllMapped(RegExp(r'(\d)\s*cm\b'), (m) => '${m[1]} $cm')
        .replaceAllMapped(RegExp(r'(\d)\s*mg\b'), (m) => '${m[1]} $mg');
  }

  Future<SpeechResult> speak(String text, String lang) async {
    try {
      await _init();
      final locale = _locales[lang] ?? 'en-US';
      final available = await _tts.isLanguageAvailable(locale);
      if (!(available == true || available == 1)) {
        return SpeechResult.languageMissing;
      }
      await _tts.setLanguage(locale);
      await _tts.stop();
      _set(true);
      await _tts.speak(speakable(text, lang));
      return SpeechResult.ok;
    } catch (_) {
      _set(false);
      return SpeechResult.error;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _set(false);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
