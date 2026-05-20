import 'dart:convert';

import 'package:cafeteria/services/cafeteria_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('오늘 날짜 메뉴 목록과 각 메뉴 상세를 API base URL로 요청한다', () async {
    final requestedUrls = <Uri>[];
    final client = CafeteriaApiClient(
      httpClient: MockClient((request) async {
        requestedUrls.add(request.url);

        if (request.url.path == '/api/menus') {
          return http.Response.bytes(
            utf8.encode('''
{
  "date": "2026-05-20",
  "cafeteriaGroups": [
    {
      "cafeteria": {"id": 1, "name": "학생식당"},
      "menus": [
        {
          "id": 1,
          "date": "2026-05-20",
          "cafeteriaId": 1,
          "mealType": "lunch",
          "title": "중식 A코스",
          "rawMenuText": "쌀밥",
          "analysisStatus": "completed"
        }
      ]
    }
  ]
}
'''),
            200,
          );
        }

        return http.Response.bytes(
          utf8.encode('''
{
  "id": 1,
  "date": "2026-05-20",
  "cafeteria": {"id": 1, "name": "학생식당"},
  "mealType": "lunch",
  "title": "중식 A코스",
  "rawMenuText": "쌀밥",
  "analysisStatus": "completed",
  "analysis": {
    "nutrition": {
      "caloriesKcal": 350,
      "carbohydrateG": 40,
      "proteinG": 25,
      "fatG": 15,
      "sodiumMg": 400
    },
    "comment": "좋아요"
  }
}
'''),
          200,
        );
      }),
    );

    final response = await client.getMenusByDate(DateTime(2026, 5, 20));

    expect(response.cafeteriaGroups.single.menus.single.nutrition.proteinG, 25);
    expect(
      requestedUrls,
      containsAllInOrder([
        Uri.parse(
          'https://cafeteria-ai-nutrition-api.ogyshjsm.workers.dev/api/menus?date=2026-05-20',
        ),
        Uri.parse(
          'https://cafeteria-ai-nutrition-api.ogyshjsm.workers.dev/api/menus/1',
        ),
      ]),
    );
  });
}
