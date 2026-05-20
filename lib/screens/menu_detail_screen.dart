import 'package:flutter/material.dart';

import '../models/allergy_warning.dart';
import '../models/meal_type.dart';
import '../models/menu_summary.dart';
import '../services/cafeteria_api_client.dart';

class MenuDetailScreen extends StatefulWidget {
  const MenuDetailScreen({
    super.key,
    required this.menu,
    required this.isSelected,
    required this.onToggleSelected,
    this.apiClient,
  });

  final MenuSummary menu;
  final bool isSelected;
  final VoidCallback onToggleSelected;
  final CafeteriaApiClient? apiClient;

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  late MenuSummary _menu = widget.menu;
  bool _isLoadingDetail = false;

  @override
  void initState() {
    super.initState();
    _loadLatestDetail();
  }

  Future<void> _loadLatestDetail() async {
    final apiClient = widget.apiClient;
    if (apiClient == null) {
      return;
    }

    setState(() {
      _isLoadingDetail = true;
    });

    try {
      final latestMenu = await apiClient.getMenuDetail(widget.menu.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _menu = latestMenu;
        _isLoadingDetail = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoadingDetail = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final nutrition = _menu.nutrition;
    final allergyWarnings = AllergyWarningDetector.detect(_menu.rawMenuText);

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('메뉴 상세'),
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          if (_isLoadingDetail) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
          ],
          _DetailHeader(
            menu: _menu,
            isSelected: widget.isSelected,
            allergyCount: allergyWarnings.length,
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: '메뉴 구성',
            child: Text(_menu.rawMenuText, style: theme.textTheme.bodyLarge),
          ),
          if (allergyWarnings.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionCard(
              title: '알레르기 주의',
              child: _AllergyWarningDetail(warnings: allergyWarnings),
            ),
          ],
          const SizedBox(height: 12),
          _SectionCard(
            title: '예상 영양 정보',
            child: Column(
              children: [
                _NutritionMetric(
                  label: '열량',
                  value: '${nutrition.caloriesKcal.round()} kcal',
                  icon: Icons.local_fire_department_outlined,
                ),
                _NutritionMetric(
                  label: '탄수화물',
                  value: '${nutrition.carbohydrateG.round()} g',
                  icon: Icons.rice_bowl_outlined,
                ),
                _NutritionMetric(
                  label: '단백질',
                  value: '${nutrition.proteinG.round()} g',
                  icon: Icons.fitness_center_outlined,
                ),
                _NutritionMetric(
                  label: '지방',
                  value: '${nutrition.fatG.round()} g',
                  icon: Icons.opacity_outlined,
                ),
                _NutritionMetric(
                  label: '나트륨',
                  value: '${nutrition.sodiumMg.round()} mg',
                  icon: Icons.water_drop_outlined,
                ),
              ],
            ),
          ),
          if (_menu.comment != null) ...[
            const SizedBox(height: 12),
            _SectionCard(
              title: 'AI 식단 코멘트',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_outlined,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _menu.comment!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: () {
            widget.onToggleSelected();
            Navigator.of(context).pop();
          },
          icon: Icon(
            widget.isSelected
                ? Icons.remove_circle_outline
                : Icons.add_circle_outline,
          ),
          label: Text(widget.isSelected ? '선택 해제하기' : '먹을 메뉴로 선택하기'),
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.menu,
    required this.isSelected,
    required this.allergyCount,
  });

  final MenuSummary menu;
  final bool isSelected;
  final int allergyCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    menu.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: colorScheme.primary),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.storefront_outlined,
                  label: menu.cafeteriaName,
                ),
                _InfoChip(
                  icon: Icons.restaurant_outlined,
                  label: menu.mealType.koLabel,
                ),
                _InfoChip(
                  icon: Icons.calendar_today_outlined,
                  label: _formatKoreanDate(menu.date),
                ),
                if (allergyCount > 0)
                  _InfoChip(
                    icon: Icons.warning_amber_rounded,
                    label: '알레르기 후보 $allergyCount개',
                  ),
                _StatusChip(status: menu.analysisStatus),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AllergyWarningDetail extends StatelessWidget {
  const _AllergyWarningDetail({required this.warnings});

  final List<AllergyWarning> warnings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final warning in warnings)
              Chip(
                avatar: Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: colorScheme.error,
                ),
                label: Text('${warning.label} 의심'),
                side: BorderSide(
                  color: colorScheme.error.withValues(alpha: 0.4),
                ),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '메뉴명과 구성 텍스트에서 감지한 주의 후보입니다. 실제 알레르기가 있다면 식당의 원재료 표시를 반드시 확인해 주세요.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AnalysisStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      AnalysisStatus.completed => colorScheme.primary,
      AnalysisStatus.pending => colorScheme.tertiary,
      AnalysisStatus.failed => colorScheme.error,
    };

    return Chip(
      label: Text(status.koLabel),
      side: BorderSide(color: color.withValues(alpha: 0.45)),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w700),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _NutritionMetric extends StatelessWidget {
  const _NutritionMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 19, color: colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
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
