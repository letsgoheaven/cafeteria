import 'package:flutter/material.dart';

import 'data/sample_menu_data.dart';
import 'screens/menu_list_screen.dart';

void main() {
  runApp(const CafeteriaApp());
}

class CafeteriaApp extends StatelessWidget {
  const CafeteriaApp({super.key});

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
      home: MenuListScreen(
        date: SampleMenuData.date,
        cafeteriaGroups: SampleMenuData.cafeteriaGroups,
      ),
    );
  }
}
