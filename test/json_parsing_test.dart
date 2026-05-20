import 'package:cafeteria/models/cafeteria_menu_group.dart';
import 'package:cafeteria/models/meal_type.dart';
import 'package:cafeteria/models/menu_summary.dart';
import 'package:cafeteria/services/cafeteria_api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('메뉴 목록 응답을 식당별 메뉴 그룹으로 변환한다', () {
    final response = MenuListResponse.fromJson({
      'date': '2026-05-05',
      'cafeteriaGroups': [
        {
          'cafeteria': {'id': 1, 'name': '학생식당'},
          'menus': [
            {
              'id': 1,
              'date': '2026-05-05',
              'cafeteriaId': 1,
              'mealType': 'lunch',
              'title': '중식 A코스',
              'rawMenuText': '쌀밥, 제육볶음, 된장국, 김치',
              'analysisStatus': 'completed',
            },
          ],
        },
      ],
    });

    expect(response.date, '2026-05-05');
    expect(response.cafeteriaGroups, hasLength(1));

    final group = response.cafeteriaGroups.single;
    expect(group, isA<CafeteriaMenuGroup>());
    expect(group.cafeteria.name, '학생식당');
    expect(group.menus.single.title, '중식 A코스');
    expect(group.menus.single.mealType, MealType.lunch);
    expect(group.menus.single.analysisStatus, AnalysisStatus.completed);
  });

  test('메뉴 상세 응답의 영양 정보와 코멘트를 변환한다', () {
    final menu = MenuSummary.fromDetailJson({
      'id': 1,
      'date': '2026-05-05',
      'cafeteria': {'id': 1, 'name': '학생식당'},
      'mealType': 'lunch',
      'title': '중식 A코스',
      'rawMenuText': '쌀밥, 제육볶음, 된장국, 김치',
      'analysisStatus': 'completed',
      'analysis': {
        'nutrition': {
          'caloriesKcal': 350,
          'carbohydrateG': 40,
          'proteinG': 25,
          'fatG': 15,
          'sodiumMg': 400,
        },
        'comment': '중식 A코스',
      },
    });

    expect(menu.cafeteriaName, '학생식당');
    expect(menu.nutrition.caloriesKcal, 350);
    expect(menu.nutrition.proteinG, 25);
    expect(menu.comment, '중식 A코스');
  });

  test('알 수 없는 enum 값은 안전한 기본값으로 변환한다', () {
    final menu = MenuSummary.fromJson({
      'id': 1,
      'date': '2026-05-05',
      'cafeteriaId': 1,
      'mealType': 'midnight',
      'title': '야식',
      'rawMenuText': '김밥',
      'analysisStatus': 'unknown',
    }, cafeteriaName: '학생식당');

    expect(menu.mealType, MealType.other);
    expect(menu.analysisStatus, AnalysisStatus.pending);
  });
}
