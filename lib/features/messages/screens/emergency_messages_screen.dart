import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';

class _Template {
  final String id;
  final String tr, en, de;
  const _Template(this.id, this.tr, this.en, this.de);
  String text(String lang) => lang == 'tr' ? tr : (lang == 'de' ? de : en);
}

const _templates = <_Template>[
  _Template(
      'injured',
      'Yardıma ihtiyacım var. Yaralıyım.',
      'I need help. I am injured.',
      'Ich brauche Hilfe. Ich bin verletzt.'),
  _Template(
      'trapped',
      'Mahsur kaldım. Lütfen yardım gönderin.',
      'I am trapped. Please send help.',
      'Ich bin eingeschlossen. Bitte schicken Sie Hilfe.'),
  _Template(
      'cant_speak',
      'Konuşamıyorum. Lütfen acil yardımı arayın (112 / 911) ve yardım gönderin.',
      'I cannot speak. Please call emergency services (112 / 911) and send help.',
      'Ich kann nicht sprechen. Bitte rufen Sie den Notruf (112 / 911) und schicken Sie Hilfe.'),
  _Template(
      'medical',
      'Acil tıbbi yardım gerekiyor.',
      'Urgent medical help is needed.',
      'Dringende medizinische Hilfe wird benötigt.'),
  _Template('safe', 'Güvendeyim, iyiyim.', 'I am safe and okay.',
      'Ich bin in Sicherheit, mir geht es gut.'),
  _Template(
      'meeting',
      'Buluşma noktasına gidiyorum.',
      'I am heading to the meeting point.',
      'Ich gehe zum Treffpunkt.'),
  _Template(
      'battery',
      'Telefonumun şarjı bitmek üzere. Yanıt veremeyebilirim.',
      'My phone battery is almost empty. I may not be able to reply.',
      'Mein Akku ist fast leer. Ich kann eventuell nicht antworten.'),
];

/// Konuşamayan veya şebekesi olmayan kişiler için hazır mesajlar.
/// Uygulama kendiliğinden SMS göndermez ve acil servisi aramaz: mesaj, kullanıcının
/// seçtiği uygulamada hazır metin olarak açılır ve gönderimi kullanıcı onaylar.
/// Konum yalnızca kullanıcı açarsa alınır; hiçbir yerde saklanmaz.
class EmergencyMessagesScreen extends StatefulWidget {
  const EmergencyMessagesScreen({super.key});

  @override
  State<EmergencyMessagesScreen> createState() =>
      _EmergencyMessagesScreenState();
}

class _EmergencyMessagesScreenState extends State<EmergencyMessagesScreen> {
  final _controller = TextEditingController();
  String _selectedId = _templates.first.id;
  String? _initLang;

  bool _withLocation = false;
  bool _locBusy = false;
  Position? _position;
  String? _locError;

  String get _lang => context.read<LocaleProvider>().locale.languageCode;

  String _t(String tr, String en, String de) {
    final l = _lang;
    return l == 'tr' ? tr : (l == 'de' ? de : en);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    if (_initLang != lang) {
      _initLang = lang;
      _applyTemplate(_selectedId);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyTemplate(String id) {
    final tpl = _templates.firstWhere((t) => t.id == id);
    _selectedId = id;
    _controller.text = tpl.text(_initLang ?? 'en');
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  /// Gönderilecek tam metin: mesaj + (isteğe bağlı) konum + cihaz saati.
  String _fullMessage() {
    final now = DateTime.now();
    final buf = StringBuffer(_controller.text.trim());
    if (_withLocation && _position != null) {
      final lat = _position!.latitude.toStringAsFixed(5);
      final lng = _position!.longitude.toStringAsFixed(5);
      final acc = _position!.accuracy.round();
      buf.write('\n${_t('Konumum', 'My location', 'Mein Standort')}: $lat, $lng (±$acc m)');
      buf.write('\nhttps://maps.google.com/?q=$lat,$lng');
    }
    buf.write('\n${_t('Saat', 'Time', 'Uhrzeit')}: ${_two(now.hour)}:${_two(now.minute)}');
    return buf.toString();
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _locBusy = true;
      _locError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw 'service';
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw 'permission';
      }
      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 20)),
        );
      } on TimeoutException {
        pos = await Geolocator.getLastKnownPosition();
      }
      if (pos == null) throw 'none';
      if (!mounted) return;
      setState(() => _position = pos);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _withLocation = false;
        _locError = switch (e) {
          'service' => _t(
              'Konum servisi kapalı. Telefon ayarlarından açın.',
              'Location services are off. Turn them on in your phone settings.',
              'Ortungsdienste sind aus. Schalten Sie sie in den Telefoneinstellungen ein.'),
          'permission' => _t(
              'Konum izni verilmedi. Konumsuz da gönderebilirsiniz.',
              'Location permission was not granted. You can still send without it.',
              'Standortberechtigung nicht erteilt. Sie können auch ohne Standort senden.'),
          _ => _t(
              'Konum alınamadı (açık havada tekrar deneyin). Konumsuz da gönderebilirsiniz.',
              'Could not get your location (try outdoors). You can still send without it.',
              'Standort nicht verfügbar (im Freien erneut versuchen). Sie können auch ohne Standort senden.'),
        };
      });
    } finally {
      if (mounted) setState(() => _locBusy = false);
    }
  }

  Future<void> _sendSms() async {
    final body = Uri.encodeComponent(_fullMessage());
    final uri = Uri.parse(Platform.isIOS ? 'sms:&body=$body' : 'sms:?body=$body');
    bool ok = false;
    try {
      ok = await launchUrl(uri);
    } catch (_) {}
    if (!ok) _shareText();
  }

  void _shareText() {
    Share.share(_fullMessage());
  }

  Future<void> _call112() async {
    try {
      await launchUrl(Uri(scheme: 'tel', path: '112'));
    } catch (_) {}
  }

  void _showFullScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _ShowScreen(
          text: _controller.text.trim(),
          extra: _withLocation && _position != null
              ? '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}'
              : null,
          closeHint: _t('Kapatmak için dokun', 'Tap to close', 'Zum Schließen tippen'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    const red = Color(0xFFE53935);

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
          title: Text(_t('Acil Mesajlar', 'Emergency Messages', 'Notfallnachrichten'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF2D0000),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: red.withValues(alpha: 0.7)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                _t(
                    'Bu ekran acil servisleri aramaz. Mesaj göndermek için şebeke gerekir; şebeke yoksa “Ekranı göster” ile telefonu yakınınızdaki birine gösterin. Can tehlikesinde önce 112\'yi arayın.',
                    'This screen does not call emergency services. Sending a message needs a network; without one, use “Show screen” to hand your phone to someone nearby. If life is at risk, call emergency services first.',
                    'Dieser Bildschirm ruft keinen Notdienst an. Zum Senden braucht es Netz; ohne Netz zeigen Sie mit „Bildschirm zeigen“ jemandem in der Nähe das Telefon. Bei Lebensgefahr zuerst den Notruf wählen.'),
                style: const TextStyle(color: Color(0xFFCCCCCC), fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _call112,
                icon: const Icon(Icons.call, color: red, size: 18),
                label: Text(_t('112\'yi ara', 'Call 112', '112 anrufen'),
                    style: const TextStyle(color: red)),
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: red)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Text(_t('Mesaj seç', 'Choose a message', 'Nachricht wählen'),
              style: TextStyle(
                  color: tp.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _templates
                .map((t) => ChoiceChip(
                      label: Text(t.text(lang),
                          style: const TextStyle(fontSize: 13)),
                      selected: _selectedId == t.id,
                      onSelected: (_) => setState(() => _applyTemplate(t.id)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            style: TextStyle(color: tp.textPrimary),
            decoration: InputDecoration(
              labelText: _t('Metin (düzenleyebilirsiniz)', 'Text (you can edit it)',
                  'Text (bearbeitbar)'),
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _withLocation,
            onChanged: _locBusy
                ? null
                : (v) {
                    setState(() => _withLocation = v);
                    if (v) {
                      _fetchLocation();
                    }
                  },
            title: Text(_t('Konumumu ekle', 'Add my location', 'Meinen Standort hinzufügen'),
                style: TextStyle(color: tp.textPrimary)),
            subtitle: Text(
              _t('İsteğe bağlı. Konum yalnızca bu mesaja eklenir; uygulama saklamaz veya sunucuya göndermez.',
                  'Optional. Your location is only added to this message; the app does not store or upload it.',
                  'Optional. Der Standort wird nur dieser Nachricht hinzugefügt; die App speichert oder überträgt ihn nicht.'),
              style: TextStyle(color: tp.textSecondary, fontSize: 12),
            ),
          ),
          if (_locBusy)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                const SizedBox(
                    width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Text(_t('Konum alınıyor…', 'Getting location…', 'Standort wird ermittelt…'),
                    style: TextStyle(color: tp.textSecondary)),
              ]),
            ),
          if (_locError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(_locError!,
                  style: const TextStyle(color: Color(0xFFFFB300), fontSize: 13)),
            ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tp.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tp.border),
            ),
            child: Text(_fullMessage(),
                style: TextStyle(color: tp.textSecondary, fontSize: 13, height: 1.4)),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _controller.text.trim().isEmpty ? null : _showFullScreen,
            icon: const Icon(Icons.fullscreen),
            label: Text(_t('Ekranı göster (iri yazı)', 'Show screen (large text)',
                'Bildschirm zeigen (große Schrift)')),
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _controller.text.trim().isEmpty ? null : _sendSms,
                icon: const Icon(Icons.sms),
                label: Text(_t('SMS', 'SMS', 'SMS')),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _controller.text.trim().isEmpty ? null : _shareText,
                icon: const Icon(Icons.share),
                label: Text(_t('Paylaş', 'Share', 'Teilen')),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Telefonu başkasına göstermek için tam ekran, iri yazılı mesaj.
class _ShowScreen extends StatefulWidget {
  final String text;
  final String? extra;
  final String closeHint;
  const _ShowScreen({required this.text, required this.extra, required this.closeHint});

  @override
  State<_ShowScreen> createState() => _ShowScreenState();
}

class _ShowScreenState extends State<_ShowScreen> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(widget.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          height: 1.25)),
                  if (widget.extra != null) ...[
                    const SizedBox(height: 24),
                    Text(widget.extra!,
                        style: const TextStyle(color: Color(0xFFFFB300), fontSize: 24)),
                  ],
                  const SizedBox(height: 40),
                  Text(widget.closeHint,
                      style: const TextStyle(color: Color(0xFF777777), fontSize: 14)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
