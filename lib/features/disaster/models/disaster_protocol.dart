/// JSON'daki `<alan>_tr / _en / _de` desenini okur; seçilen dil yoksa
/// İngilizceye düşer.
dynamic _pick(Map<String, dynamic> j, String field, String lang) =>
    j['${field}_$lang'] ?? j['${field}_en'];

class DisasterPhase {
  final String phase;
  final List<String> steps;

  const DisasterPhase({required this.phase, required this.steps});

  factory DisasterPhase.fromJson(Map<String, dynamic> json, String lang) =>
      DisasterPhase(
        phase: _pick(json, 'phase', lang) as String,
        steps: (_pick(json, 'steps', lang) as List<dynamic>).cast<String>(),
      );
}

class DisasterProtocol {
  final String id;
  final String title;
  final String icon;
  final String color;
  final List<DisasterPhase> phases;

  const DisasterProtocol({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.phases,
  });

  factory DisasterProtocol.fromJson(Map<String, dynamic> json, String lang) =>
      DisasterProtocol(
        id: json['id'] as String,
        title: _pick(json, 'title', lang) as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
        phases: (json['phases'] as List<dynamic>)
            .map((p) => DisasterPhase.fromJson(p as Map<String, dynamic>, lang))
            .toList(),
      );
}
