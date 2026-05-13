import 'package:flutter/material.dart';

import '../models/cafeteria_menu_group.dart';
import '../models/meal_type.dart';
import '../models/menu_summary.dart';
import '../models/selected_menu_line.dart';
import 'nutrition_summary_screen.dart';

class MenuListScreen extends StatefulWidget {
  const MenuListScreen({
    super.key,
    required this.date,
    required this.cafeteriaGroups,
  });

  final String date;
  final List<CafeteriaMenuGroup> cafeteriaGroups;

  @override
  State<MenuListScreen> createState() => _MenuListScreenState();
}

class _MenuListScreenState extends State<MenuListScreen> {
  final Set<int> _selectedMenuIds = <int>{};

  List<MenuSummary> get _allMenus => widget.cafeteriaGroups
      .expand((group) => group.menus)
      .toList(growable: false);

  List<SelectedMenuLine> get _selectedMenus => _allMenus
      .where((menu) => _selectedMenuIds.contains(menu.id))
      .map((menu) => menu.toSelectedLine())
      .toList(growable: false);

  void _toggleMenu(MenuSummary menu) {
    setState(() {
      if (_selectedMenuIds.contains(menu.id)) {
        _selectedMenuIds.remove(menu.id);
      } else {
        _selectedMenuIds.add(menu.id);
      }
    });
  }

  void _openSummary() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NutritionSummaryScreen(
          summaryDate: widget.date,
          menus: _selectedMenus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedCount = _selectedMenuIds.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 학식'),
        titleTextStyle: theme.textTheme.headlineSmall?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w900,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
        children: [
          _DateHeader(date: widget.date),
          const SizedBox(height: 14),
          Text(
            selectedCount == 0
                ? '먹을 메뉴를 선택해 주세요'
                : '선택한 메뉴 $selectedCount개',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          for (final group in widget.cafeteriaGroups) ...[
            _CafeteriaSection(
              group: group,
              selectedMenuIds: _selectedMenuIds,
              onToggle: _toggleMenu,
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: selectedCount == 0 ? null : _openSummary,
          icon: const Icon(Icons.summarize_outlined),
          label: Text(
            selectedCount == 0 ? '메뉴를 선택하면 요약을 볼 수 있어요' : '선택 메뉴 요약 보기',
          ),
        ),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.date});

  final String date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.22),
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '오늘 메뉴',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatKoreanDate(date),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CafeteriaSection extends StatelessWidget {
  const _CafeteriaSection({
    required this.group,
    required this.selectedMenuIds,
    required this.onToggle,
  });

  final CafeteriaMenuGroup group;
  final Set<int> selectedMenuIds;
  final ValueChanged<MenuSummary> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.cafeteria.name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (final menu in group.menus)
          _MenuCard(
            menu: menu,
            isSelected: selectedMenuIds.contains(menu.id),
            onToggle: () => onToggle(menu),
          ),
      ],
    );
  }
}

String _formatKoreanDate(String date) {
  final parsed = DateTime.tryParse(date);
  if (parsed == null) {
    return date;
  }

  const weekdays = <String>['월', '화', '수', '목', '금', '토', '일'];
  final weekday = weekdays[parsed.weekday - 1];

  return '${parsed.year}년 ${parsed.month}월 ${parsed.day}일 $weekday요일';
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.menu,
    required this.isSelected,
    required this.onToggle,
  });

  final MenuSummary menu;
  final bool isSelected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle(),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            menu.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _StatusPill(status: menu.analysisStatus),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      menu.mealType.koLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      menu.rawMenuText,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final AnalysisStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      AnalysisStatus.completed => theme.colorScheme.primary,
      AnalysisStatus.pending => theme.colorScheme.tertiary,
      AnalysisStatus.failed => theme.colorScheme.error,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          status.koLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
