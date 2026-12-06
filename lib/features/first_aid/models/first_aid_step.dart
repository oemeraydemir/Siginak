/// JSON'daki `<alan>_tr / _en / _de` desenini okur; seçilen dil yoksa
/// İngilizceye düşer.
String _pick(Map<String, dynamic> j, String field, String lang) {
  final v = j['${field}_$lang'] ?? j['${field}_en'];
  return v as String;
}

class FirstAidOption {
  final String text;
  final int nextStep;
  final String? action;

  const FirstAidOption({
    required this.text,
    required this.nextStep,
    this.action,
  });

  factory FirstAidOption.fromJson(Map<String, dynamic> json, String lang) {
    return FirstAidOption(
      text: _pick(json, 'text', lang),
      nextStep: json['nextStep'] as int,
      action: json['action'] as String?,
    );
  }
}

class FirstAidStep {
  final int id;
  final String instruction;
  final List<FirstAidOption> options;

  const FirstAidStep({
    required this.id,
    required this.instruction,
    required this.options,
  });

  factory FirstAidStep.fromJson(Map<String, dynamic> json, String lang) {
    final rawOptions = json['options'] as List<dynamic>;
    return FirstAidStep(
      id: json['id'] as int,
      instruction: _pick(json, 'instruction', lang),
      options: rawOptions
          .map((o) =>
              FirstAidOption.fromJson(o as Map<String, dynamic>, lang))
          .toList(),
    );
  }
}

class FirstAidCategory {
  final String id;
  final String title;
  final int initialStep;
  final List<FirstAidStep> steps;

  const FirstAidCategory({
    required this.id,
    required this.title,
    required this.initialStep,
    required this.steps,
  });

  factory FirstAidCategory.fromJson(Map<String, dynamic> json, String lang) {
    final rawSteps = json['steps'] as List<dynamic>;
    return FirstAidCategory(
      id: json['id'] as String,
      title: _pick(json, 'title', lang),
      initialStep: json['initialStep'] as int,
      steps: rawSteps
          .map((s) => FirstAidStep.fromJson(s as Map<String, dynamic>, lang))
          .toList(),
    );
  }
}
