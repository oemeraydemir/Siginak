class SurvivalTip {
  final String methodTr, methodEn, methodDe;
  final String stepsTr, stepsEn, stepsDe;

  const SurvivalTip({
    required this.methodTr,
    required this.methodEn,
    required this.methodDe,
    required this.stepsTr,
    required this.stepsEn,
    required this.stepsDe,
  });

  factory SurvivalTip.fromJson(Map<String, dynamic> json) => SurvivalTip(
        methodTr: json['method_tr'] as String,
        methodEn: json['method_en'] as String,
        methodDe: json['method_de'] as String,
        stepsTr: json['steps_tr'] as String,
        stepsEn: json['steps_en'] as String,
        stepsDe: json['steps_de'] as String,
      );

  String method(String lang) => lang == 'tr'
      ? methodTr
      : lang == 'de'
          ? methodDe
          : methodEn;
  String steps(String lang) => lang == 'tr'
      ? stepsTr
      : lang == 'de'
          ? stepsDe
          : stepsEn;
}

class SurvivalGuideSection {
  final String titleTr, titleEn, titleDe;
  final List<SurvivalTip> items;

  const SurvivalGuideSection({
    required this.titleTr,
    required this.titleEn,
    required this.titleDe,
    required this.items,
  });

  factory SurvivalGuideSection.fromJson(Map<String, dynamic> json) =>
      SurvivalGuideSection(
        titleTr: json['title_tr'] as String,
        titleEn: json['title_en'] as String,
        titleDe: json['title_de'] as String,
        items: (json['items'] as List<dynamic>)
            .map((i) => SurvivalTip.fromJson(i as Map<String, dynamic>))
            .toList(),
      );

  String title(String lang) => lang == 'tr'
      ? titleTr
      : lang == 'de'
          ? titleDe
          : titleEn;
}
