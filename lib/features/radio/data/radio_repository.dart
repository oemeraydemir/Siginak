import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/radio_models.dart';

class RadioRepository {
  Future<List<RadioFrequency>> loadEmergencyFrequencies(String lang) async {
    final raw =
        await rootBundle.loadString('assets/data/radio_frequencies.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['emergency_frequencies'] as List<dynamic>)
        .map((e) => RadioFrequency.fromJson(e as Map<String, dynamic>, lang))
        .toList();
  }

  Future<List<OnlineRadioStation>> loadOnlineStations(String lang) async {
    final raw =
        await rootBundle.loadString('assets/data/radio_frequencies.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['online_radio_streams'] as List<dynamic>)
        .map((e) =>
            OnlineRadioStation.fromJson(e as Map<String, dynamic>, lang))
        .toList();
  }

  Future<List<LegalFrequency>> loadLegalFrequencies() async {
    final raw =
        await rootBundle.loadString('assets/data/radio_frequencies.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final guide = json['walkie_talkie_guide'] as Map<String, dynamic>;
    return (guide['legal_frequencies'] as List<dynamic>)
        .map((e) => LegalFrequency.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, String>> loadMorseCodes() async {
    final raw =
        await rootBundle.loadString('assets/data/radio_frequencies.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final guide = json['walkie_talkie_guide'] as Map<String, dynamic>;
    return Map<String, String>.from(guide['morse_codes'] as Map);
  }

  Future<Map<String, String>> loadPhoneticAlphabet() async {
    final raw =
        await rootBundle.loadString('assets/data/radio_frequencies.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final guide = json['walkie_talkie_guide'] as Map<String, dynamic>;
    return Map<String, String>.from(guide['phonetic_alphabet'] as Map);
  }
}
