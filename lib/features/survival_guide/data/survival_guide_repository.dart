import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/guide_item.dart';

class SurvivalGuideRepository {
  static const _assetPath = 'assets/data/survival_guide.json';

  Future<List<SurvivalGuideSection>> loadSections() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final decoded = json.decode(jsonString) as Map<String, dynamic>;
    final rawSections = decoded['sections'] as List<dynamic>;
    return rawSections
        .map((s) => SurvivalGuideSection.fromJson(s as Map<String, dynamic>))
        .toList();
  }
}
