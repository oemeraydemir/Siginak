import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';

/// Merkezi dil yardımcısı.
/// Artık her ekranda ayrı `String t(...)` tanımlamak yok.
///
/// Kullanım (widget build içi — reaktif):
///   final l = LangHelper.of(context);
///   Text(l.t('Türkçe', 'English', 'Deutsch'))
class LangHelper {
  final String _code;
  const LangHelper(this._code);

  static LangHelper of(BuildContext context) {
    final code = context.watch<LocaleProvider>().locale.languageCode;
    return LangHelper(code);
  }

  String t(String tr, String en, String de) =>
      _code == 'tr' ? tr : _code == 'de' ? de : en;

  String get code => _code;
  bool get isTr => _code == 'tr';
  bool get isEn => _code == 'en';
  bool get isDe => _code == 'de';
}

/// BuildContext extension — tek satır kullanım için
extension LangContext on BuildContext {
  String t(String tr, String en, String de) {
    final code = read<LocaleProvider>().locale.languageCode;
    return code == 'tr' ? tr : code == 'de' ? de : en;
  }

  String get lang => read<LocaleProvider>().locale.languageCode;
}
