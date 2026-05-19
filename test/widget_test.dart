import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cafeteria/main.dart';

void main() {
  testWidgets('오늘의 학식 화면이 첫 화면으로 표시된다', (WidgetTester tester) async {
    await tester.pumpWidget(const CafeteriaApp());

    expect(find.text('오늘의 학식'), findsOneWidget);
    expect(find.text('학생식당'), findsOneWidget);
    expect(find.text('중식 A코스'), findsOneWidget);
    expect(find.text('먹을 메뉴를 선택해 주세요'), findsOneWidget);
    expect(find.text('알레르기 주의 후보: 대두, 돼지고기'), findsOneWidget);
  });

  testWidgets('선택 메뉴가 없으면 요약 버튼이 비활성화된다', (WidgetTester tester) async {
    await tester.pumpWidget(const CafeteriaApp());

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '선택 메뉴 요약 보기'),
    );

    expect(button.onPressed, isNull);
  });

  testWidgets('메뉴 체크 후 요약 화면으로 이동해 합산 정보를 표시한다', (WidgetTester tester) async {
    await tester.pumpWidget(const CafeteriaApp());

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
    await tester.pumpWidget(const CafeteriaApp());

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
    await tester.pumpWidget(const CafeteriaApp());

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
}
