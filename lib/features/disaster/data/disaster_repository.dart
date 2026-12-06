import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/disaster_protocol.dart';

class DisasterRepository {
  /// [lang]: 'tr' | 'en' | 'de'. Dosya okunamazsa boş liste döner; ekran
  /// bunu bir hata mesajı olarak gösterir, uygulama çökmez.
  Future<List<DisasterProtocol>> loadProtocols(String lang) async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/disaster_protocols.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (json['protocols'] as List<dynamic>)
          .map((p) =>
              DisasterProtocol.fromJson(p as Map<String, dynamic>, lang))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
