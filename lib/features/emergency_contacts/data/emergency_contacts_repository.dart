import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/emergency_contact.dart';

class EmergencyContactsRepository {
  Future<List<EmergencyRegion>> loadRegions(String languageCode) async {
    final raw =
        await rootBundle.loadString('assets/data/emergency_contacts.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['regions'] as List<dynamic>)
        .map((r) => EmergencyRegion.fromJson(
              r as Map<String, dynamic>,
              languageCode,
            ))
        .toList();
  }
}
