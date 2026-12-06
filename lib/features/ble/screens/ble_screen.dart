import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../services/ble_service.dart';

/// Yakındaki Bluetooth cihazlarını gösterir. Mesajlaşma/SOS yayını YAPMAZ.
class BleScreen extends StatefulWidget {
  const BleScreen({super.key});

  @override
  State<BleScreen> createState() => _BleScreenState();
}

class _BleScreenState extends State<BleScreen> {
  late final BleService _ble;

  @override
  void initState() {
    super.initState();
    _ble = BleService()..addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ble.removeListener(_refresh);
    _ble.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    String t(String tr, String en, String de) =>
        lang == 'tr' ? tr : (lang == 'de' ? de : en);

    final status = switch (_ble.state) {
      BleScanState.idle => t('Hazır', 'Ready', 'Bereit'),
      BleScanState.scanning => t('Taranıyor…', 'Scanning…', 'Suche läuft…'),
      BleScanState.noPermission => t(
          'Bluetooth izni verilmedi', 'Bluetooth permission denied',
          'Bluetooth-Berechtigung verweigert'),
      BleScanState.unsupported => t('Bu cihaz Bluetooth LE desteklemiyor',
          'Bluetooth LE not supported', 'Bluetooth LE nicht unterstützt'),
      BleScanState.done => _ble.nearbyDevices.isEmpty
          ? t('Cihaz bulunamadı', 'No devices found', 'Keine Geräte gefunden')
          : t('${_ble.nearbyDevices.length} cihaz bulundu',
              '${_ble.nearbyDevices.length} device(s) found',
              '${_ble.nearbyDevices.length} Gerät(e) gefunden'),
    };

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(t('Yakındaki Bluetooth', 'Nearby Bluetooth', 'Bluetooth in der Nähe')),
        actions: [
          IconButton(
            icon: Icon(_ble.isScanning ? Icons.stop : Icons.bluetooth_searching),
            tooltip: _ble.isScanning
                ? t('Durdur', 'Stop', 'Stopp')
                : t('Tara', 'Scan', 'Suchen'),
            onPressed: _ble.isScanning ? _ble.stopScan : _ble.startScan,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tp.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              t('Bu ekran yalnızca yakındaki Bluetooth cihazlarını listeler. '
                  'Mesaj göndermez, SOS yaymaz. Yardım çağırmak için 112\'yi ara.',
                  'This screen only lists nearby Bluetooth devices. It does not '
                      'send messages or broadcast an SOS. To get help, call emergency services.',
                  'Dieser Bildschirm listet nur Bluetooth-Geräte in der Nähe. Er sendet '
                      'keine Nachrichten und keinen SOS-Ruf. Für Hilfe den Notruf wählen.'),
              style: TextStyle(color: tp.textSecondary, height: 1.4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(status, style: TextStyle(color: tp.textSecondary)),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _ble.nearbyDevices.length,
              itemBuilder: (_, i) {
                final r = _ble.nearbyDevices[i];
                final name = r.device.platformName.isNotEmpty
                    ? r.device.platformName
                    : t('Adsız cihaz', 'Unnamed device', 'Unbenanntes Gerät');
                return ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: Text(name),
                  subtitle: Text('RSSI ${r.rssi} dBm'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
