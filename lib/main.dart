import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'data/sample_menu_data.dart';
import 'firebase_options.dart';
import 'models/cafeteria_menu_group.dart';
import 'services/app_auth_service.dart';
import 'services/cafeteria_api_client.dart';
import 'screens/menu_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = await _createAuthService();
  runApp(CafeteriaApp(authService: authService));
}

Future<AppAuthService> _createAuthService() async {
  final FirebaseOptions options;
  try {
    options = DefaultFirebaseOptions.currentPlatform;
  } on UnsupportedError {
    return const DisabledAuthService();
  }

  if (_isPlaceholderFirebaseOptions(options)) {
    return const DisabledAuthService();
  }

  await Firebase.initializeApp(options: options);
  return FirebaseGoogleAuthService();
}

bool _isPlaceholderFirebaseOptions(FirebaseOptions options) {
  return options.apiKey.startsWith('REPLACE_WITH') ||
      options.appId.startsWith('REPLACE_WITH') ||
      options.projectId.startsWith('REPLACE_WITH');
}

class CafeteriaApp extends StatelessWidget {
  const CafeteriaApp({
    super.key,
    this.apiClient,
    this.authService = const DisabledAuthService(),
    this.useApi = true,
    this.currentTime,
  });

  final CafeteriaApiClient? apiClient;
  final AppAuthService authService;
  final bool useApi;
  final DateTime? currentTime;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '학식',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        cardTheme: const CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
        useMaterial3: true,
      ),
      home: useApi
          ? MenuListLoader(
              apiClient: apiClient ?? CafeteriaApiClient(),
              authService: authService,
              currentTime: currentTime,
            )
          : MenuListScreen(
              date: SampleMenuData.date,
              cafeteriaGroups: SampleMenuData.cafeteriaGroups,
              authService: authService,
              currentTime: currentTime,
            ),
    );
  }
}

class MenuListLoader extends StatefulWidget {
  const MenuListLoader({
    super.key,
    required this.apiClient,
    required this.authService,
    this.currentTime,
  });

  final CafeteriaApiClient apiClient;
  final AppAuthService authService;
  final DateTime? currentTime;

  @override
  State<MenuListLoader> createState() => _MenuListLoaderState();
}

class _MenuListLoaderState extends State<MenuListLoader> {
  late final Future<_MenuListLoadState> _loadState = _loadMenus();

  Future<_MenuListLoadState> _loadMenus() async {
    try {
      final response = await widget.apiClient.getMenusByDate(DateTime.now());
      if (_hasNoMenus(response.cafeteriaGroups)) {
        return const _MenuListLoadState(
          date: SampleMenuData.date,
          cafeteriaGroups: SampleMenuData.cafeteriaGroups,
          notice: '오늘 등록된 메뉴가 없어 샘플 데이터 표시 중',
        );
      }

      return _MenuListLoadState(
        date: response.date,
        cafeteriaGroups: response.cafeteriaGroups,
      );
    } on Object {
      return const _MenuListLoadState(
        date: SampleMenuData.date,
        cafeteriaGroups: SampleMenuData.cafeteriaGroups,
        notice: 'API 연결 실패, 샘플 데이터 표시 중',
      );
    }
  }

  bool _hasNoMenus(List<CafeteriaMenuGroup> cafeteriaGroups) =>
      cafeteriaGroups.every((group) => group.menus.isEmpty);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_MenuListLoadState>(
      future: _loadState,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const _LoadingScreen();
        }

        final state = snapshot.data!;
        return MenuListScreen(
          date: state.date,
          cafeteriaGroups: state.cafeteriaGroups,
          notice: state.notice,
          apiClient: widget.apiClient,
          authService: widget.authService,
          currentTime: widget.currentTime,
        );
      },
    );
  }
}

class _MenuListLoadState {
  const _MenuListLoadState({
    required this.date,
    required this.cafeteriaGroups,
    this.notice,
  });

  final String date;
  final List<CafeteriaMenuGroup> cafeteriaGroups;
  final String? notice;
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      body: const Center(child: CircularProgressIndicator()),
    );
  }
}
