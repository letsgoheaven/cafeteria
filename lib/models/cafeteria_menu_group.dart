import 'cafeteria.dart';
import 'menu_summary.dart';

/// OpenAPI `CafeteriaMenuGroup`와 같은 식당별 메뉴 묶음.
class CafeteriaMenuGroup {
  const CafeteriaMenuGroup({
    required this.cafeteria,
    required this.menus,
  });

  final Cafeteria cafeteria;
  final List<MenuSummary> menus;
}
