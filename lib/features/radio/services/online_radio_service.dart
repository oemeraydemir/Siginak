import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../models/radio_models.dart';

class OnlineRadioService extends ChangeNotifier {
  final _player = AudioPlayer();

  OnlineRadioStation? _current;
  bool _playing = false;
  bool _loading = false;
  String _error = '';

  OnlineRadioStation? get current => _current;
  bool get isPlaying => _playing;
  bool get isLoading => _loading;
  String get error => _error;

  // Üçüncü taraf yayın adresleri zamanla değişebilir. Adresler JSON'dan
  // gelir; çalmazsa kullanıcıya hata gösterilir ve uygulama çökmez.
  // (Önceki sürümde "ARD Inforadio" yanlışlıkla Deutschlandfunk Kultur'a,
  // "DW" ise doğrulanamayan bir adrese bağlıydı; ikisi de kaldırıldı.)

  OnlineRadioService() {
    _player.onPlayerStateChanged.listen((state) {
      _playing = state == PlayerState.playing;

      notifyListeners();
    });
    _player.onPlayerComplete.listen((_) {
      _playing = false;
      _loading = false;
      notifyListeners();
    });
  }

  Future<void> play(OnlineRadioStation station) async {
    if (_current?.id == station.id && _playing) {
      await stop();
      return;
    }
    _current = station;
    _loading = true;
    _error = '';
    notifyListeners();
    try {
      await _player.stop();
      await _player.play(UrlSource(station.streamUrl));
    } catch (e) {
      _error = 'Stream error: check internet connection';
      _loading = false;
      _playing = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _playing = false;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
