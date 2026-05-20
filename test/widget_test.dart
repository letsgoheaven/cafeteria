import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cafeteria/main.dart';
import 'package:cafeteria/models/cafeteria.dart';
import 'package:cafeteria/models/cafeteria_menu_group.dart';
import 'package:cafeteria/models/meal_type.dart';
import 'package:cafeteria/models/menu_summary.dart';
import 'package:cafeteria/models/nutrition_facts.dart';
import 'package:cafeteria/services/cafeteria_api_client.dart';
import 'package:cafeteria/screens/menu_list_screen.dart';

void main() {
  testWidgets('오늘의 학식 화면이 첫 화면으로 표시된다', (WidgetTester tester) async {
    await tester.pumpWidget(_sampleAppAtLunch());

    expect(find.text('오늘의 학식'), findsOneWidget);
    expect(find.text('학생식당'), findsOneWidget);
    expect(find.text('중식 A코스'), findsOneWidget);
    expect(find.text('먹을 메뉴를 선택해 주세요'), findsOneWidget);
    expect(find.text('알레르기 주의 후보: 대두, 돼지고기'), findsOneWidget);
  });

  testWidgets('선택 메뉴가 없으면 요약 버튼이 비활성화된다', (WidgetTester tester) async {
    await tester.pumpWidget(_sampleAppAtLunch());

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '선택 메뉴 요약 보기'),
    );

    expect(button.onPressed, isNull);
  });

  testWidgets('메뉴 체크 후 요약 화면으로 이동해 합산 정보를 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(_sampleAppAtLunch());

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('선택한 메뉴 1개 · 약 850 kcal'), findsOneWidget);

    await tester.tap(find.text('선택 메뉴 요약 보기'));
    await tester.pumpAndSettle();

    expect(find.text('선택 메뉴 요약'), findsOneWidget);
    expect(find.text('총 영양정보'), findsOneWidget);
    expect(find.text('1일 권장량 대비'), findsOneWidget);
    expect(find.text('총 열량 850 kcal'), findsOneWidget);
    expect(find.textContaining('43%'), findsOneWidget);
    await tester.drag(find.byType(Scrollable), const Offset(0, -260));
    await tester.pumpAndSettle();

    expect(find.text('종합 코멘트'), findsOneWidget);
    expect(find.text('좋은 점'), findsOneWidget);
    expect(find.text('주의할 점'), findsOneWidget);
    expect(find.text('다음 끼니 팁'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('중식 A코스'),
      180,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();

    expect(find.text('중식 A코스'), findsOneWidget);
  });

  testWidgets('메뉴 카드를 누르면 상세 화면으로 이동하고 상세에서 선택할 수 있다', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_sampleAppAtLunch());

    await tester.tap(find.text('중식 A코스'));
    await tester.pumpAndSettle();

    expect(find.text('메뉴 상세'), findsOneWidget);
    expect(find.text('알레르기 주의'), findsOneWidget);
    expect(find.text('대두 의심'), findsOneWidget);
    expect(find.text('돼지고기 의심'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('예상 영양 정보'),
      160,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(find.text('예상 영양 정보'), findsOneWidget);
    expect(find.text('먹을 메뉴로 선택하기'), findsOneWidget);

    await tester.tap(find.text('먹을 메뉴로 선택하기'));
    await tester.pumpAndSettle();

    expect(find.text('선택한 메뉴 1개 · 약 850 kcal'), findsOneWidget);
  });

  testWidgets('요약 화면에서 선택 메뉴를 해제하면 목록 화면 선택 상태가 갱신된다', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_sampleAppAtLunch());

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('선택 메뉴 요약 보기'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byTooltip('선택 해제'),
      180,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('선택 해제'));
    await tester.pumpAndSettle();

    expect(find.text('먹을 메뉴를 선택해 주세요'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '선택 메뉴 요약 보기'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('API가 빈 메뉴를 반환하면 샘플 데이터를 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(
      CafeteriaApp(apiClient: _EmptyMenuApiClient(), currentTime: _lunchTime),
    );
    await tester.pumpAndSettle();

    expect(find.text('오늘 등록된 메뉴가 없어 샘플 데이터 표시 중'), findsOneWidget);
    expect(find.text('학생식당'), findsOneWidget);
    expect(find.text('중식 A코스'), findsOneWidget);
  });

  testWidgets('저녁 시간에는 석식 메뉴만 먼저 표시된다', (WidgetTester tester) async {
    await tester.pumpWidget(
      CafeteriaApp(useApi: false, currentTime: _dinnerTime),
    );

    expect(find.text('석식'), findsOneWidget);
    expect(find.text('중식 A코스'), findsNothing);
    expect(find.text('모든 메뉴 보기'), findsOneWidget);
  });

  testWidgets('모든 메뉴 보기를 누르면 다른 시간대 메뉴도 표시된다', (WidgetTester tester) async {
    await tester.pumpWidget(
      CafeteriaApp(useApi: false, currentTime: _dinnerTime),
    );

    await tester.tap(find.text('모든 메뉴 보기'));
    await tester.pumpAndSettle();

    expect(find.text('중식 A코스'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('석식'),
      180,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(find.text('석식'), findsOneWidget);
  });

  testWidgets('메뉴는 아침, 점심, 저녁 순서로 표시된다', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MenuListScreen(
          date: '2026-05-20',
          currentTime: _lunchTime,
          cafeteriaGroups: const [
            CafeteriaMenuGroup(
              cafeteria: Cafeteria(id: 1, name: '학생식당'),
              menus: [
                MenuSummary(
                  id: 3,
                  date: '2026-05-20',
                  cafeteriaId: 1,
                  cafeteriaName: '학생식당',
                  mealType: MealType.dinner,
                  title: '저녁 식단',
                  rawMenuText: '저녁 구성',
                  analysisStatus: AnalysisStatus.completed,
                  nutrition: NutritionFacts.zero,
                ),
                MenuSummary(
                  id: 1,
                  date: '2026-05-20',
                  cafeteriaId: 1,
                  cafeteriaName: '학생식당',
                  mealType: MealType.breakfast,
                  title: '아침 식단',
                  rawMenuText: '아침 구성',
                  analysisStatus: AnalysisStatus.completed,
                  nutrition: NutritionFacts.zero,
                ),
                MenuSummary(
                  id: 2,
                  date: '2026-05-20',
                  cafeteriaId: 1,
                  cafeteriaName: '학생식당',
                  mealType: MealType.lunch,
                  title: '점심 식단',
                  rawMenuText: '점심 구성',
                  analysisStatus: AnalysisStatus.completed,
                  nutrition: NutritionFacts.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('모든 메뉴 보기'));
    await tester.pumpAndSettle();

    final breakfastTop = tester.getTopLeft(find.text('아침 식단')).dy;
    final lunchTop = tester.getTopLeft(find.text('점심 식단')).dy;
    final dinnerTop = tester.getTopLeft(find.text('저녁 식단')).dy;

    expect(breakfastTop, lessThan(lunchTop));
    expect(lunchTop, lessThan(dinnerTop));
  });
}

final _lunchTime = DateTime(2026, 5, 20, 11);
final _dinnerTime = DateTime(2026, 5, 20, 15);

Widget _sampleAppAtLunch() =>
    CafeteriaApp(useApi: false, currentTime: _lunchTime);

class _EmptyMenuApiClient extends CafeteriaApiClient {
  @override
  Future<MenuListResponse> getMenusByDate(DateTime date) async =>
      const MenuListResponse(date: '2026-05-20', cafeteriaGroups: []);
}
