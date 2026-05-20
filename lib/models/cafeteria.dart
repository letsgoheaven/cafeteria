/// OpenAPI `Cafeteria`와 같은 로컬 UI 모델.
class Cafeteria {
  const Cafeteria({required this.id, required this.name});

  final int id;
  final String name;

  factory Cafeteria.fromJson(Map<String, dynamic> json) =>
      Cafeteria(id: (json['id'] as num).toInt(), name: json['name'] as String);
}
