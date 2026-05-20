import 'meal_type.dart';
import 'nutrition_facts.dart';
import 'selected_menu_line.dart';

enum AnalysisStatus { pending, completed, failed }

extension AnalysisStatusParsing on AnalysisStatus {
  static AnalysisStatus fromJson(Object? value) => switch (value) {
    'completed' => AnalysisStatus.completed,
    'failed' => AnalysisStatus.failed,
    _ => AnalysisStatus.pending,
  };
}

extension AnalysisStatusLabel on AnalysisStatus {
  String get koLabel => switch (this) {
    AnalysisStatus.pending => '분석 대기',
    AnalysisStatus.completed => '분석 완료',
    AnalysisStatus.failed => '분석 실패',
  };
}

/// OpenAPI `MenuSummary`에 화면 검증용 영양 정보를 더한 로컬 모델.
class MenuSummary {
  const MenuSummary({
    required this.id,
    required this.date,
    required this.cafeteriaId,
    required this.cafeteriaName,
    required this.mealType,
    required this.title,
    required this.rawMenuText,
    required this.analysisStatus,
    required this.nutrition,
    this.comment,
  });

  final int id;
  final String date;
  final int cafeteriaId;
  final String cafeteriaName;
  final MealType mealType;
  final String title;
  final String rawMenuText;
  final AnalysisStatus analysisStatus;
  final NutritionFacts nutrition;
  final String? comment;

  factory MenuSummary.fromJson(
    Map<String, dynamic> json, {
    required String cafeteriaName,
    NutritionFacts nutrition = NutritionFacts.zero,
    String? comment,
  }) => MenuSummary(
    id: (json['id'] as num).toInt(),
    date: json['date'] as String,
    cafeteriaId: (json['cafeteriaId'] as num).toInt(),
    cafeteriaName: cafeteriaName,
    mealType: MealTypeParsing.fromJson(json['mealType']),
    title: json['title'] as String,
    rawMenuText: json['rawMenuText'] as String,
    analysisStatus: AnalysisStatusParsing.fromJson(json['analysisStatus']),
    nutrition: nutrition,
    comment: comment,
  );

  factory MenuSummary.fromDetailJson(Map<String, dynamic> json) {
    final cafeteria = json['cafeteria'] as Map<String, dynamic>;
    final analysis = json['analysis'] as Map<String, dynamic>?;
    final nutritionJson = analysis?['nutrition'] as Map<String, dynamic>?;

    return MenuSummary(
      id: (json['id'] as num).toInt(),
      date: json['date'] as String,
      cafeteriaId: (cafeteria['id'] as num).toInt(),
      cafeteriaName: cafeteria['name'] as String,
      mealType: MealTypeParsing.fromJson(json['mealType']),
      title: json['title'] as String,
      rawMenuText: json['rawMenuText'] as String,
      analysisStatus: AnalysisStatusParsing.fromJson(json['analysisStatus']),
      nutrition: nutritionJson == null
          ? NutritionFacts.zero
          : NutritionFacts.fromJson(nutritionJson),
      comment: analysis?['comment'] as String?,
    );
  }

  SelectedMenuLine toSelectedLine() => SelectedMenuLine(
    id: id,
    date: date,
    cafeteriaName: cafeteriaName,
    mealType: mealType,
    title: title,
    rawMenuText: rawMenuText,
    nutrition: nutrition,
  );
}
