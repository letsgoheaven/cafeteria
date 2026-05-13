import 'meal_type.dart';
import 'nutrition_facts.dart';
import 'selected_menu_line.dart';

enum AnalysisStatus {
  pending,
  completed,
  failed,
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
