import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cafeteria_menu_group.dart';
import '../models/menu_summary.dart';
import 'api_config.dart';

class MenuListResponse {
  const MenuListResponse({required this.date, required this.cafeteriaGroups});

  final String date;
  final List<CafeteriaMenuGroup> cafeteriaGroups;

  factory MenuListResponse.fromJson(Map<String, dynamic> json) =>
      MenuListResponse(
        date: json['date'] as String,
        cafeteriaGroups: (json['cafeteriaGroups'] as List<dynamic>)
            .map(
              (group) =>
                  CafeteriaMenuGroup.fromJson(group as Map<String, dynamic>),
            )
            .toList(growable: false),
      );
}

class CafeteriaApiException implements Exception {
  const CafeteriaApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CafeteriaApiClient {
  CafeteriaApiClient({http.Client? httpClient, Uri? baseUri})
    : _httpClient = httpClient ?? http.Client(),
      _baseUri = baseUri ?? ApiConfig.baseUri;

  final http.Client _httpClient;
  final Uri _baseUri;

  Future<MenuListResponse> getMenusByDate(DateTime date) async {
    final json = await _getJson(
      _uri('/menus', <String, String>{'date': _formatDate(date)}),
    );
    final response = MenuListResponse.fromJson(json);

    return MenuListResponse(
      date: response.date,
      cafeteriaGroups: await _withMenuDetails(response.cafeteriaGroups),
    );
  }

  Future<MenuSummary> getMenuDetail(int menuId) async {
    final json = await _getJson(_uri('/menus/$menuId'));
    return MenuSummary.fromDetailJson(json);
  }

  Future<List<CafeteriaMenuGroup>> _withMenuDetails(
    List<CafeteriaMenuGroup> groups,
  ) async {
    final menus = groups.expand((group) => group.menus).toList(growable: false);
    final detailedMenus = await Future.wait(
      menus.map((menu) async {
        try {
          return await getMenuDetail(menu.id);
        } on Object {
          return menu;
        }
      }),
    );
    final detailsById = <int, MenuSummary>{
      for (final menu in detailedMenus) menu.id: menu,
    };

    return groups
        .map(
          (group) => CafeteriaMenuGroup(
            cafeteria: group.cafeteria,
            menus: group.menus
                .map((menu) => detailsById[menu.id] ?? menu)
                .toList(growable: false),
          ),
        )
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _httpClient.get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CafeteriaApiException('API 요청 실패 (${response.statusCode}): $uri');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const CafeteriaApiException('API 응답 형식이 올바르지 않습니다.');
    }

    return decoded;
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final basePath = _baseUri.path.endsWith('/')
        ? _baseUri.path.substring(0, _baseUri.path.length - 1)
        : _baseUri.path;
    final nextPath = path.startsWith('/') ? path : '/$path';

    return _baseUri.replace(
      path: '$basePath$nextPath',
      queryParameters: queryParameters,
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');

    return '${local.year}-$month-$day';
  }
}
