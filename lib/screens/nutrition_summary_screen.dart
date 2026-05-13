import 'package:flutter/material.dart';

import '../models/meal_type.dart';
import '../models/nutrition_facts.dart';
import '../models/selected_menu_line.dart';

/// 선택한 메뉴 목록과 영양 합산 결과를 보여주는 화면.
class NutritionSummaryScreen extends StatelessWidget {
  const NutritionSummaryScreen({
    super.key,
    required this.summaryDate,
    required this.menus,
  });

  final String summaryDate;
  final List<SelectedMenuLine> menus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = NutritionFacts.sum(menus.map((menu) => menu.nutrition));
    const reference = NutritionFacts.dailyReference;

    return Scaffold(
      appBar: AppBar(
        title: const Text('선택 메뉴 요약'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            summaryDate,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '선택한 메뉴 ${menus.length}개',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _TotalNutritionCard(total: total),
          const SizedBox(height: 12),
          _DailyReferenceCard(total: total, reference: reference),
          const SizedBox(height: 12),
          _CommentCard(total: total, reference: reference),
          const SizedBox(height: 20),
          Text(
            '선택한 메뉴',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...menus.map((m) => _MenuTile(line: m)),
        ],
      ),
    );
  }
}

class _TotalNutritionCard extends StatelessWidget {
  const _TotalNutritionCard({required this.total});

  final NutritionFacts total;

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
              '총 영양정보',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _NutrientChip(
                  label: '총 열량',
                  value: '${total.caloriesKcal.round()} kcal',
                ),
                _NutrientChip(
                  label: '총 탄수화물',
                  value: '${total.carbohydrateG.round()} g',
                ),
                _NutrientChip(
                  label: '총 단백질',
                  value: '${total.proteinG.round()} g',
                ),
                _NutrientChip(
                  label: '총 지방',
                  value: '${total.fatG.round()} g',
                ),
                _NutrientChip(
                  label: '총 나트륨',
                  value: '${total.sodiumMg.round()} mg',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyReferenceCard extends StatelessWidget {
  const _DailyReferenceCard({
    required this.total,
    required this.reference,
  });

  final NutritionFacts total;
  final NutritionFacts reference;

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
              '1일 권장량 대비',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _ReferenceRow(
              label: '열량',
              value: total.caloriesKcal,
              reference: reference.caloriesKcal,
              unit: 'kcal',
            ),
            _ReferenceRow(
              label: '탄수화물',
              value: total.carbohydrateG,
              reference: reference.carbohydrateG,
              unit: 'g',
            ),
            _ReferenceRow(
              label: '단백질',
              value: total.proteinG,
              reference: reference.proteinG,
              unit: 'g',
            ),
            _ReferenceRow(
              label: '지방',
              value: total.fatG,
              reference: reference.fatG,
              unit: 'g',
            ),
            _ReferenceRow(
              label: '나트륨',
              value: total.sodiumMg,
              reference: reference.sodiumMg,
              unit: 'mg',
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({
    required this.label,
    required this.value,
    required this.reference,
    required this.unit,
  });

  final String label;
  final double value;
  final double reference;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = reference == 0 ? 0.0 : value / reference;
    final status = _comparisonStatus(ratio);
    final color = _statusColor(theme.colorScheme, status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${value.round()} / ${reference.round()} $unit · ${(ratio * 100).round()}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            minHeight: 8,
            borderRadius: BorderRadius.circular(999),
          ),
          const SizedBox(height: 4),
          Text(
            status.label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.total,
    required this.reference,
  });

  final NutritionFacts total;
  final NutritionFacts reference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.restaurant_menu_outlined,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '종합 코멘트',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _buildComment(total, reference),
                    style: theme.textTheme.bodyMedium,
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

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.line});

  final SelectedMenuLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = line.nutrition;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              line.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${line.cafeteriaName} · ${line.mealType.koLabel}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (line.rawMenuText != null) ...[
              const SizedBox(height: 8),
              Text(
                line.rawMenuText!,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _NutrientChip(
                  label: '열량',
                  value: '${n.caloriesKcal.round()} kcal',
                ),
                _NutrientChip(
                  label: '탄수화물',
                  value: '${n.carbohydrateG.round()} g',
                ),
                _NutrientChip(
                  label: '단백질',
                  value: '${n.proteinG.round()} g',
                ),
                _NutrientChip(
                  label: '지방',
                  value: '${n.fatG.round()} g',
                ),
                _NutrientChip(
                  label: '나트륨',
                  value: '${n.sodiumMg.round()} mg',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NutrientChip extends StatelessWidget {
  const _NutrientChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      visualDensity: VisualDensity.compact,
      label: Text('$label $value'),
      labelStyle: theme.textTheme.labelMedium,
      side: BorderSide(color: theme.colorScheme.outlineVariant),
    );
  }
}

enum _ComparisonStatus {
  low('낮음'),
  normal('적정'),
  high('높음');

  const _ComparisonStatus(this.label);

  final String label;
}

_ComparisonStatus _comparisonStatus(double ratio) {
  if (ratio < 0.7) {
    return _ComparisonStatus.low;
  }
  if (ratio > 1.1) {
    return _ComparisonStatus.high;
  }
  return _ComparisonStatus.normal;
}

Color _statusColor(ColorScheme colorScheme, _ComparisonStatus status) =>
    switch (status) {
      _ComparisonStatus.low => colorScheme.tertiary,
      _ComparisonStatus.normal => colorScheme.primary,
      _ComparisonStatus.high => colorScheme.error,
    };

String _buildComment(NutritionFacts total, NutritionFacts reference) {
  final proteinRatio = total.proteinG / reference.proteinG;
  final sodiumRatio = total.sodiumMg / reference.sodiumMg;
  final fatRatio = total.fatG / reference.fatG;

  if (sodiumRatio > 1.1 && proteinRatio >= 1.0) {
    return '선택한 메뉴 기준 단백질은 충분하지만 나트륨 섭취량이 높은 편입니다.';
  }
  if (sodiumRatio > 1.1) {
    return '나트륨이 권장량보다 높습니다. 국물이나 짠 반찬은 조금 남기는 편이 좋습니다.';
  }
  if (fatRatio > 1.1) {
    return '지방 섭취량이 높은 편입니다. 다음 끼니는 가벼운 메뉴로 맞추면 좋습니다.';
  }
  if (proteinRatio < 0.7) {
    return '단백질이 조금 부족합니다. 달걀, 두부, 고기 반찬을 함께 챙기면 좋습니다.';
  }
  return '전체적으로 1일 권장량 대비 무난한 선택입니다.';
}
