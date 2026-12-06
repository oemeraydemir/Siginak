/// `<alan>_tr / _en / _de` varsa onu, yoksa düz alanı okur.
String _pick(Map<String, dynamic> j, String field, String lang) =>
    (j['${field}_$lang'] ?? j[field]) as String;

class RadioFrequency {
  final String id;
  final String name;
  final double frequencyMhz;
  final String band;
  final String type;
  final String region;
  final String description;
  final String usage;
  final String modulation;

  const RadioFrequency({
    required this.id,
    required this.name,
    required this.frequencyMhz,
    required this.band,
    required this.type,
    required this.region,
    required this.description,
    required this.usage,
    required this.modulation,
  });

  factory RadioFrequency.fromJson(Map<String, dynamic> j,
          [String lang = 'en']) =>
      RadioFrequency(
        id: j['id'] as String,
        name: _pick(j, 'name', lang),
        frequencyMhz: (j['frequency_mhz'] as num).toDouble(),
        band: j['band'] as String,
        type: j['type'] as String,
        region: _pick(j, 'region', lang),
        description: _pick(j, 'description', lang),
        usage: _pick(j, 'usage', lang),
        modulation: j['modulation'] as String,
      );

  String get formattedFrequency {
    if (frequencyMhz < 1.0)
      return '${(frequencyMhz * 1000).toStringAsFixed(0)} kHz';
    return '${frequencyMhz.toStringAsFixed(3)} MHz';
  }
}

class OnlineRadioStation {
  final String id;
  final String name;
  final String country;
  final String type;
  final String streamUrl;
  final String description;
  final bool emergencyBroadcasts;

  const OnlineRadioStation({
    required this.id,
    required this.name,
    required this.country,
    required this.type,
    required this.streamUrl,
    required this.description,
    required this.emergencyBroadcasts,
  });

  factory OnlineRadioStation.fromJson(Map<String, dynamic> j,
          [String lang = 'en']) =>
      OnlineRadioStation(
        id: j['id'] as String,
        name: j['name'] as String,
        country: j['country'] as String,
        type: j['type'] as String,
        streamUrl: j['stream_url'] as String,
        description: _pick(j, 'description', lang),
        emergencyBroadcasts: j['emergency_broadcasts'] as bool,
      );
}

class LegalFrequency {
  final String name;
  final String range;
  final int channels;
  final int powerLimitMw;
  final bool licenseRequired;
  final String rangeKm;
  final String notes;

  const LegalFrequency({
    required this.name,
    required this.range,
    required this.channels,
    required this.powerLimitMw,
    required this.licenseRequired,
    required this.rangeKm,
    required this.notes,
  });

  factory LegalFrequency.fromJson(Map<String, dynamic> j) => LegalFrequency(
        name: j['name'] as String,
        range: j['range'] as String,
        channels: j['channels'] as int,
        powerLimitMw: j['power_limit_mw'] as int,
        licenseRequired: j['license_required'] as bool,
        rangeKm: j['range_km'] as String,
        notes: j['notes'] as String,
      );
}
