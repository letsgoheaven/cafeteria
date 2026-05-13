import '../models/cafeteria.dart';
import '../models/cafeteria_menu_group.dart';
import '../models/meal_type.dart';
import '../models/menu_summary.dart';
import '../models/nutrition_facts.dart';

/// API 연결 전 화면 검증용 메뉴 목록 데이터.
class SampleMenuData {
  SampleMenuData._();

  static const String date = '2026-05-13';

  static const List<CafeteriaMenuGroup> cafeteriaGroups =
      <CafeteriaMenuGroup>[
    CafeteriaMenuGroup(
      cafeteria: Cafeteria(id: 1, name: '학생식당'),
      menus: <MenuSummary>[
        MenuSummary(
          id: 101,
          date: date,
          cafeteriaId: 1,
          cafeteriaName: '학생식당',
          mealType: MealType.lunch,
          title: '중식 A코스',
          rawMenuText: '쌀밥, 제육볶음, 된장국, 김치',
          analysisStatus: AnalysisStatus.completed,
          comment: '단백질은 충분한 편이나 나트륨이 다소 높을 수 있습니다.',
          nutrition: NutritionFacts(
            caloriesKcal: 850,
            carbohydrateG: 105,
            proteinG: 34,
            fatG: 30,
            sodiumMg: 1600,
          ),
        ),
        MenuSummary(
          id: 102,
          date: date,
          cafeteriaId: 1,
          cafeteriaName: '학생식당',
          mealType: MealType.lunch,
          title: '중식 B코스',
          rawMenuText: '카레라이스, 돈까스, 샐러드',
          analysisStatus: AnalysisStatus.pending,
          nutrition: NutritionFacts(
            caloriesKcal: 920,
            carbohydrateG: 112,
            proteinG: 28,
            fatG: 36,
            sodiumMg: 1400,
          ),
        ),
      ],
    ),
    CafeteriaMenuGroup(
      cafeteria: Cafeteria(id: 2, name: '기숙사식당'),
      menus: <MenuSummary>[
        MenuSummary(
          id: 201,
          date: date,
          cafeteriaId: 2,
          cafeteriaName: '기숙사식당',
          mealType: MealType.dinner,
          title: '석식',
          rawMenuText: '잡곡밥, 닭갈비, 미역국, 깍두기',
          analysisStatus: AnalysisStatus.completed,
          comment: '열량과 단백질 균형이 무난한 메뉴입니다.',
          nutrition: NutritionFacts(
            caloriesKcal: 720,
            carbohydrateG: 88,
            proteinG: 38,
            fatG: 22,
            sodiumMg: 980,
          ),
        ),
      ],
    ),
  ];
}
