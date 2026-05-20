/// OpenAPI `NutritionFacts`와 동일 필드 (kcal, g, mg).
class NutritionFacts {
  const NutritionFacts({
    required this.caloriesKcal,
    required this.carbohydrateG,
    required this.proteinG,
    required this.fatG,
    required this.sodiumMg,
  });

  final double caloriesKcal;
  final double carbohydrateG;
  final double proteinG;
  final double fatG;
  final double sodiumMg;

  factory NutritionFacts.fromJson(Map<String, dynamic> json) => NutritionFacts(
    caloriesKcal: _number(json['caloriesKcal']),
    carbohydrateG: _number(json['carbohydrateG']),
    proteinG: _number(json['proteinG']),
    fatG: _number(json['fatG']),
    sodiumMg: _number(json['sodiumMg']),
  );

  static const NutritionFacts zero = NutritionFacts(
    caloriesKcal: 0,
    carbohydrateG: 0,
    proteinG: 0,
    fatG: 0,
    sodiumMg: 0,
  );

  static const NutritionFacts dailyReference = NutritionFacts(
    caloriesKcal: 2000,
    carbohydrateG: 324,
    proteinG: 55,
    fatG: 54,
    sodiumMg: 2000,
  );

  NutritionFacts operator +(NutritionFacts o) => NutritionFacts(
    caloriesKcal: caloriesKcal + o.caloriesKcal,
    carbohydrateG: carbohydrateG + o.carbohydrateG,
    proteinG: proteinG + o.proteinG,
    fatG: fatG + o.fatG,
    sodiumMg: sodiumMg + o.sodiumMg,
  );

  static NutritionFacts sum(Iterable<NutritionFacts> items) =>
      items.fold<NutritionFacts>(zero, (total, item) => total + item);

  static double _number(Object? value) => switch (value) {
    num n => n.toDouble(),
    String s => double.tryParse(s) ?? 0,
    _ => 0,
  };
}
