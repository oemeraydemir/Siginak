class EmergencyContact {
  final String name;
  final String number;
  final String description;

  const EmergencyContact({
    required this.name,
    required this.number,
    required this.description,
  });

  /// Picks the localized field for [languageCode] ('tr' | 'en' | 'de'),
  /// falling back to English if a translation is missing for a language
  /// that hasn't been fully translated yet.
  static String _pick(
    Map<String, dynamic> json,
    String field,
    String languageCode,
  ) {
    return (json['${field}_$languageCode'] ?? json['${field}_en'] ?? '')
        as String;
  }

  factory EmergencyContact.fromJson(
    Map<String, dynamic> json,
    String languageCode,
  ) =>
      EmergencyContact(
        name: _pick(json, 'name', languageCode),
        number: json['number'] as String,
        description: _pick(json, 'description', languageCode),
      );
}

class EmergencyRegion {
  final String region;
  final List<EmergencyContact> contacts;

  const EmergencyRegion({required this.region, required this.contacts});

  factory EmergencyRegion.fromJson(
    Map<String, dynamic> json,
    String languageCode,
  ) =>
      EmergencyRegion(
        region: EmergencyContact._pick(json, 'region', languageCode),
        contacts: (json['contacts'] as List<dynamic>)
            .map((c) => EmergencyContact.fromJson(
                  c as Map<String, dynamic>,
                  languageCode,
                ))
            .toList(),
      );
}
