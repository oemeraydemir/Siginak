import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/first_aid_step.dart';

class FirstAidRepository {
  static const _assetPath = 'assets/data/first_aid.json';

  /// [lang]: 'tr' | 'en' | 'de' (bilinmeyen kod İngilizceye düşer).
  /// Dosya okunamazsa boş liste döner; ekran bunu "içerik yüklenemedi"
  /// olarak gösterir, uygulama çökmez.
  Future<List<FirstAidCategory>> loadCategories(String lang) async {
    try {
      final jsonString = await rootBundle.loadString(_assetPath);
      final decoded = json.decode(jsonString) as Map<String, dynamic>;
      final rawCategories = decoded['categories'] as List<dynamic>;
      return rawCategories
          .map((c) =>
              FirstAidCategory.fromJson(c as Map<String, dynamic>, lang))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
