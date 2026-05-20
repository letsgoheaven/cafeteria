/// OpenAPI `MealType`과 동일한 식사 구분.
enum MealType { breakfast, lunch, dinner, other }

extension MealTypeParsing on MealType {
  static MealType fromJson(Object? value) => switch (value) {
    'breakfast' => MealType.breakfast,
    'lunch' => MealType.lunch,
    'dinner' => MealType.dinner,
    _ => MealType.other,
  };
}

extension MealTypeLabel on MealType {
  String get koLabel => switch (this) {
    MealType.breakfast => '아침',
    MealType.lunch => '점심',
    MealType.dinner => '저녁',
    MealType.other => '기타',
  };
}

extension MealTypeSortOrder on MealType {
  int get sortOrder => switch (this) {
    MealType.breakfast => 0,
    MealType.lunch => 1,
    MealType.dinner => 2,
    MealType.other => 3,
  };
}
