import 'cafeteria.dart';
import 'menu_summary.dart';

/// OpenAPI `CafeteriaMenuGroup`와 같은 식당별 메뉴 묶음.
class CafeteriaMenuGroup {
  const CafeteriaMenuGroup({required this.cafeteria, required this.menus});

  final Cafeteria cafeteria;
  final List<MenuSummary> menus;

  factory CafeteriaMenuGroup.fromJson(Map<String, dynamic> json) {
    final cafeteria = Cafeteria.fromJson(
      json['cafeteria'] as Map<String, dynamic>,
    );

    return CafeteriaMenuGroup(
      cafeteria: cafeteria,
      menus: (json['menus'] as List<dynamic>)
          .map(
            (menu) => MenuSummary.fromJson(
              menu as Map<String, dynamic>,
              cafeteriaName: cafeteria.name,
            ),
          )
          .toList(growable: false),
    );
  }
}
