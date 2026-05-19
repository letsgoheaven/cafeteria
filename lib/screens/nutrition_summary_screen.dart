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
    this.onRemoveMenu,
  });

  final String summaryDate;
  final List<SelectedMenuLine> menus;
  final ValueChanged<int>? onRemoveMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = NutritionFacts.sum(menus.map((menu) => menu.nutrition));
    const reference = NutritionFacts.dailyReference;

    return Scaffold(
      appBar: AppBar(title: const Text('선택 메뉴 요약')),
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
          if (menus.isEmpty) ...[
            const _EmptySummaryCard(),
          ] else ...[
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
            ...menus.map(
              (m) => _MenuTile(
                line: m,
                onRemove: onRemoveMenu == null
                    ? null
                    : () {
                        onRemoveMenu!(m.id);
                        Navigator.of(context).pop();
                      },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptySummaryCard extends StatelessWidget {
  const _EmptySummaryCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.checklist_outlined,
              size: 42,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              '선택된 메뉴가 없습니다',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '이전 화면에서 먹을 메뉴를 체크하면 영양 합산을 볼 수 있어요.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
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
                _NutrientChip(label: '총 지방', value: '${total.fatG.round()} g'),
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
  const _DailyReferenceCard({required this.total, required this.reference});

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
  const _CommentCard({required this.total, required this.reference});

  final NutritionFacts total;
  final NutritionFacts reference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final comment = _buildComment(total, reference);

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
                    comment.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CommentSection(
                    title: '좋은 점',
                    items: comment.goodPoints,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 10),
                  _CommentSection(
                    title: '주의할 점',
                    items: comment.watchPoints,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '다음 끼니 팁',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(comment.nextMealTip, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentSection extends StatelessWidget {
  const _CommentSection({
    required this.title,
    required this.items,
    required this.color,
  });

  final String title;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Icon(Icons.circle, size: 5, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.line, this.onRemove});

  final SelectedMenuLine line;
  final VoidCallback? onRemove;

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    line.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: '선택 해제',
                    onPressed: onRemove,
                    icon: const Icon(Icons.close),
                  ),
              ],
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
              Text(line.rawMenuText!, style: theme.textTheme.bodySmall),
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
                _NutrientChip(label: '단백질', value: '${n.proteinG.round()} g'),
                _NutrientChip(label: '지방', value: '${n.fatG.round()} g'),
                _NutrientChip(label: '나트륨', value: '${n.sodiumMg.round()} mg'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NutrientChip extends StatelessWidget {
  const _NutrientChip({required this.label, required this.value});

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

class _DietComment {
  const _DietComment({
    required this.summary,
    required this.goodPoints,
    required this.watchPoints,
    required this.nextMealTip,
  });

  final String summary;
  final List<String> goodPoints;
  final List<String> watchPoints;
  final String nextMealTip;
}

_DietComment _buildComment(NutritionFacts total, NutritionFacts reference) {
  final caloriesRatio = total.caloriesKcal / reference.caloriesKcal;
  final carbohydrateRatio = total.carbohydrateG / reference.carbohydrateG;
  final proteinRatio = total.proteinG / reference.proteinG;
  final sodiumRatio = total.sodiumMg / reference.sodiumMg;
  final fatRatio = total.fatG / reference.fatG;

  final goodPoints = <String>[];
  final watchPoints = <String>[];

  if (proteinRatio >= 0.7 && proteinRatio <= 1.25) {
    goodPoints.add('단백질이 권장량 대비 무난해서 포만감 유지에 도움이 됩니다.');
  } else if (proteinRatio > 1.25) {
    goodPoints.add('단백질 섭취가 충분한 편입니다.');
  }

  if (caloriesRatio <= 0.55) {
    goodPoints.add('한 끼 기준 열량 부담은 크지 않은 편입니다.');
  }

  if (fatRatio <= 0.7) {
    goodPoints.add('지방 섭취량이 비교적 낮아 가볍게 먹기 좋습니다.');
  }

  if (goodPoints.isEmpty) {
    goodPoints.add('선택한 메뉴들의 영양 정보가 한 화면에 정리되어 조절 포인트를 확인하기 쉽습니다.');
  }

  if (sodiumRatio > 1.1) {
    watchPoints.add('나트륨이 1일 권장량을 넘습니다. 국물, 김치, 장류는 양을 줄이는 편이 좋습니다.');
  } else if (sodiumRatio > 0.7) {
    watchPoints.add('나트륨 비율이 높은 편입니다. 짠 반찬을 추가로 더 먹는 것은 피하는 편이 좋습니다.');
  }

  if (fatRatio > 1.1) {
    watchPoints.add('지방이 1일 권장량을 넘습니다. 튀김류나 기름진 사이드는 줄이는 편이 좋습니다.');
  } else if (fatRatio > 0.75) {
    watchPoints.add('지방 비율이 낮지는 않습니다. 다음 끼니는 담백한 메뉴가 잘 맞습니다.');
  }

  if (proteinRatio < 0.7) {
    watchPoints.add('단백질이 부족합니다. 달걀, 두부, 생선, 고기 반찬을 함께 챙기면 좋습니다.');
  }

  if (carbohydrateRatio > 0.75) {
    watchPoints.add('탄수화물 비율이 높은 편입니다. 밥이나 면 양을 조금 조절해도 좋습니다.');
  }

  if (caloriesRatio > 0.7) {
    watchPoints.add('열량이 하루 기준에서 꽤 큰 비중을 차지합니다. 간식은 가볍게 잡는 편이 좋습니다.');
  }

  if (watchPoints.isEmpty) {
    watchPoints.add('특별히 과한 영양소는 보이지 않습니다. 실제 섭취량만 과하지 않게 유지하면 좋습니다.');
  }

  final summary = _buildSummary(
    caloriesRatio: caloriesRatio,
    proteinRatio: proteinRatio,
    sodiumRatio: sodiumRatio,
    fatRatio: fatRatio,
  );

  return _DietComment(
    summary: summary,
    goodPoints: goodPoints,
    watchPoints: watchPoints,
    nextMealTip: _buildNextMealTip(
      proteinRatio: proteinRatio,
      sodiumRatio: sodiumRatio,
      fatRatio: fatRatio,
      carbohydrateRatio: carbohydrateRatio,
      caloriesRatio: caloriesRatio,
    ),
  );
}

String _buildSummary({
  required double caloriesRatio,
  required double proteinRatio,
  required double sodiumRatio,
  required double fatRatio,
}) {
  final highCount = <double>[
    caloriesRatio,
    sodiumRatio,
    fatRatio,
  ].where((ratio) => ratio > 1.1).length;

  if (highCount >= 2) {
    return '오늘 선택은 포만감은 충분하지만 일부 영양소가 과한 편입니다.';
  }

  if (sodiumRatio > 1.1) {
    return proteinRatio >= 0.7
        ? '단백질은 괜찮지만 나트륨 섭취량이 높은 편입니다.'
        : '나트륨은 높고 단백질은 부족해서 메뉴 균형을 조금 보완하면 좋습니다.';
  }

  if (fatRatio > 1.1) {
    return '지방 섭취량이 높은 편이라 다음 끼니에서 균형을 맞추는 게 좋습니다.';
  }

  if (proteinRatio < 0.7) {
    return '전체 열량 대비 단백질이 조금 부족한 선택입니다.';
  }

  if (caloriesRatio < 0.35) {
    return '가볍게 먹기 좋은 선택입니다. 활동량이 많다면 단백질이나 채소를 조금 더해도 좋습니다.';
  }

  return '전체적으로 1일 권장량 대비 무난한 선택입니다.';
}

String _buildNextMealTip({
  required double proteinRatio,
  required double sodiumRatio,
  required double fatRatio,
  required double carbohydrateRatio,
  required double caloriesRatio,
}) {
  if (sodiumRatio > 1.1 || fatRatio > 1.1) {
    return '다음 끼니는 국물과 튀김을 피하고, 구운 단백질과 채소 위주로 고르면 균형을 맞추기 좋습니다.';
  }

  if (proteinRatio < 0.7) {
    return '다음 끼니에는 단백질 반찬을 먼저 고르고 밥이나 면 양을 평소대로 맞춰 보세요.';
  }

  if (carbohydrateRatio > 0.75) {
    return '다음 끼니는 밥보다 반찬 비중을 조금 높이고, 음료나 디저트는 줄이는 편이 좋습니다.';
  }

  if (caloriesRatio < 0.35) {
    return '오후 활동량이 많다면 견과류, 달걀, 두유처럼 부담이 적은 보충 간식을 더해도 좋습니다.';
  }

  return '다음 끼니도 비슷한 균형을 유지하되, 채소 반찬을 하나 더 챙기면 더 좋습니다.';
}
