import 'dart:async';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:torch_light/torch_light.dart';

/// Morse SOS Service.
/// Handles camera permission via permission_handler before toggling torch.
class MorseService {
  static const _dot = 200;
  static const _dash = 600;
  static const _gap = 200;
  static const _letterGap = 600;
  static const _cycleGap = 1400;

  static const _sosPattern = <_Sym>[
    _Sym.dot,
    _Sym.dot,
    _Sym.dot,
    _Sym.letterGap,
    _Sym.dash,
    _Sym.dash,
    _Sym.dash,
    _Sym.letterGap,
    _Sym.dot,
    _Sym.dot,
    _Sym.dot,
    _Sym.cycleGap,
  ];

  bool _running = false;
  bool get isRunning => _running;

  /// Returns null on success, or an error string if permission denied.
  Future<String?> start(void Function() onUpdate) async {
    if (_running) return null;

    final status = await Permission.camera.request();
    if (!status.isGranted) {
      return 'Camera permission is required for the flashlight.\nPlease grant it in Settings.';
    }

    _running = true;
    onUpdate();
    _loop(onUpdate);
    return null;
  }

  void stop(void Function() onUpdate) {
    _running = false;
    TorchLight.disableTorch().catchError((_) {});
    onUpdate();
  }

  Future<void> _loop(void Function() onUpdate) async {
    while (_running) {
      for (final sym in _sosPattern) {
        if (!_running) break;
        switch (sym) {
          case _Sym.dot:
            await _flash(_dot);
            break;
          case _Sym.dash:
            await _flash(_dash);
            break;
          case _Sym.letterGap:
            await Future.delayed(const Duration(milliseconds: _letterGap));
            break;
          case _Sym.cycleGap:
            await Future.delayed(const Duration(milliseconds: _cycleGap));
            break;
        }
        if (!_running) break;
        if (sym == _Sym.dot || sym == _Sym.dash) {
          await Future.delayed(const Duration(milliseconds: _gap));
        }
      }
    }
    TorchLight.disableTorch().catchError((_) {});
  }

  Future<void> _flash(int ms) async {
    try {
      await TorchLight.enableTorch();
      HapticFeedback.lightImpact();
      await Future.delayed(Duration(milliseconds: ms));
      await TorchLight.disableTorch();
    } catch (_) {
      await Future.delayed(Duration(milliseconds: ms));
    }
  }
}

enum _Sym { dot, dash, letterGap, cycleGap }
