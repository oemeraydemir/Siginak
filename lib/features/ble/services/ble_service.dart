import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

enum BleScanState { idle, scanning, noPermission, unsupported, done }

/// Yakındaki Bluetooth LE cihazlarını listeler.
///
/// DİKKAT: Bu servis mesaj GÖNDERMEZ ve ALMAZ. Cihazlar arası mesajlaşma
/// (mesh) henüz gerçek bir protokolle uygulanmadığı için uygulama bunu
/// hiçbir yerde vaat etmemelidir.
class BleService extends ChangeNotifier {
  final List<ScanResult> nearbyDevices = [];
  BleScanState _state = BleScanState.idle;
  StreamSubscription<List<ScanResult>>? _sub;

  BleScanState get state => _state;
  bool get isScanning => _state == BleScanState.scanning;

  Future<void> startScan() async {
    if (isScanning) return;
    try {
      if (!await FlutterBluePlus.isSupported) {
        _setState(BleScanState.unsupported);
        return;
      }
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse, // yalnızca Android 11 ve altı için gerekir
      ].request();
      final scanOk = statuses[Permission.bluetoothScan]?.isGranted ?? false;
      final locOk = statuses[Permission.locationWhenInUse]?.isGranted ?? false;
      // Android 12+: BLUETOOTH_SCAN yeterli; Android 11-: konum izni gerekir.
      if (!scanOk && !locOk) {
        _setState(BleScanState.noPermission);
        return;
      }

      nearbyDevices.clear();
      _setState(BleScanState.scanning);
      await _sub?.cancel();
      _sub = FlutterBluePlus.scanResults.listen((results) {
        nearbyDevices
          ..clear()
          ..addAll(results);
        notifyListeners();
      });
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      await Future.delayed(const Duration(seconds: 8));
    } catch (_) {
      // Sessizce "bitti" durumuna düş; ekran sonucu gösterir.
    } finally {
      await stopScan();
    }
  }

  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}
    await _sub?.cancel();
    _sub = null;
    if (_state != BleScanState.noPermission &&
        _state != BleScanState.unsupported) {
      _setState(BleScanState.done);
    }
  }

  void _setState(BleScanState s) {
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }
}
