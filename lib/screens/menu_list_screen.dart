import 'package:flutter/material.dart';

import '../models/allergy_warning.dart';
import '../models/cafeteria_menu_group.dart';
import '../models/meal_type.dart';
import '../models/menu_summary.dart';
import '../models/selected_menu_line.dart';
import '../services/app_auth_service.dart';
import '../services/cafeteria_api_client.dart';
import 'menu_detail_screen.dart';
import 'nutrition_summary_screen.dart';

class MenuListScreen extends StatefulWidget {
  const MenuListScreen({
    super.key,
    required this.date,
    required this.cafeteriaGroups,
    this.notice,
    this.apiClient,
    this.authService = const DisabledAuthService(),
    this.currentTime,
  });

  final String date;
  final List<CafeteriaMenuGroup> cafeteriaGroups;
  final String? notice;
  final CafeteriaApiClient? apiClient;
  final AppAuthService authService;
  final DateTime? currentTime;

  @override
  State<MenuListScreen> createState() => _MenuListScreenState();
}

class _MenuListScreenState extends State<MenuListScreen> {
  final Set<int> _selectedMenuIds = <int>{};
  bool _showAllMenus = false;
  bool _isSigningIn = false;

  MealType get _activeMealType =>
      _mealTypeForTime(widget.currentTime ?? DateTime.now());

  List<MenuSummary> get _allMenus => widget.cafeteriaGroups
      .expand((group) => group.menus)
      .toList(growable: false);

  List<SelectedMenuLine> get _selectedMenus => _allMenus
      .where((menu) => _selectedMenuIds.contains(menu.id))
      .map((menu) => menu.toSelectedLine())
      .toList(growable: false);

  List<CafeteriaMenuGroup> get _visibleCafeteriaGroups {
    if (_showAllMenus) {
      return widget.cafeteriaGroups;
    }

    return widget.cafeteriaGroups
        .map(
          (group) => CafeteriaMenuGroup(
            cafeteria: group.cafeteria,
            menus: group.menus
                .where((menu) => menu.mealType == _activeMealType)
                .toList(growable: false),
          ),
        )
        .where((group) => group.menus.isNotEmpty)
        .toList(growable: false);
  }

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
          onRemoveMenu: (menuId) {
            setState(() {
              _selectedMenuIds.remove(menuId);
            });
          },
        ),
      ),
    );
  }

  void _openDetail(MenuSummary menu) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MenuDetailScreen(
          menu: menu,
          isSelected: _selectedMenuIds.contains(menu.id),
          onToggleSelected: () => _toggleMenu(menu),
          apiClient: widget.apiClient,
        ),
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isSigningIn = true;
    });

    try {
      await widget.authService.signInWithGoogle();
    } on AuthSignInCanceledException catch (error) {
      _showAuthMessage(error.message);
    } on AuthException catch (error) {
      _showAuthMessage(error.message);
    } on Object {
      _showAuthMessage('Google sign-in failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSigningIn = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await widget.authService.signOut();
    } on AuthException catch (error) {
      _showAuthMessage(error.message);
    } on Object {
      _showAuthMessage('Sign-out failed. Please try again.');
    }
  }

  void _showAuthMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedCount = _selectedMenuIds.length;
    final selectedCalories = _selectedMenus.fold<double>(
      0,
      (sum, menu) => sum + menu.nutrition.caloriesKcal,
    );
    final visibleCafeteriaGroups = _visibleCafeteriaGroups;
    final visibleMenuCount = visibleCafeteriaGroups.fold<int>(
      0,
      (sum, group) => sum + group.menus.length,
    );

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('오늘의 학식'),
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: theme.textTheme.headlineSmall?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w900,
        ),
        actions: [
          StreamBuilder<AppAuthUser?>(
            stream: widget.authService.authStateChanges,
            builder: (context, snapshot) {
              return _AuthAction(
                user: snapshot.data,
                isSigningIn: _isSigningIn,
                onSignIn: _signInWithGoogle,
                onSignOut: _signOut,
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
        children: [
          if (widget.notice != null) ...[
            _NoticeBanner(message: widget.notice!),
            const SizedBox(height: 12),
          ],
          _DateHeader(
            date: widget.date,
            cafeteriaCount: visibleCafeteriaGroups.length,
            menuCount: visibleMenuCount,
          ),
          const SizedBox(height: 14),
          _MealFilterControls(
            activeMealType: _activeMealType,
            showAllMenus: _showAllMenus,
            onShowCurrentMeal: () {
              setState(() {
                _showAllMenus = false;
              });
            },
            onShowAllMenus: () {
              setState(() {
                _showAllMenus = true;
              });
            },
          ),
          const SizedBox(height: 14),
          _SelectionGuide(
            selectedCount: selectedCount,
            selectedCalories: selectedCalories,
          ),
          const SizedBox(height: 18),
          if (visibleCafeteriaGroups.isEmpty)
            _EmptyMealSection(
              activeMealType: _activeMealType,
              onShowAllMenus: () {
                setState(() {
                  _showAllMenus = true;
                });
              },
            )
          else
            for (final group in visibleCafeteriaGroups) ...[
              _CafeteriaSection(
                group: group,
                selectedMenuIds: _selectedMenuIds,
                onToggle: _toggleMenu,
                onOpenDetail: _openDetail,
              ),
              const SizedBox(height: 18),
            ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: _BottomSummaryBar(
          selectedCount: selectedCount,
          selectedCalories: selectedCalories,
          onOpenSummary: selectedCount == 0 ? null : _openSummary,
        ),
      ),
    );
  }
}

MealType _mealTypeForTime(DateTime time) {
  final minutes = time.hour * 60 + time.minute;
  const lunchEndsAt = 14 * 60;

  return minutes < lunchEndsAt ? MealType.lunch : MealType.dinner;
}

class _AuthAction extends StatelessWidget {
  const _AuthAction({
    required this.user,
    required this.isSigningIn,
    required this.onSignIn,
    required this.onSignOut,
  });

  final AppAuthUser? user;
  final bool isSigningIn;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentUser = user;

    if (currentUser == null) {
      return TextButton.icon(
        onPressed: isSigningIn ? null : onSignIn,
        icon: isSigningIn
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.login_outlined),
        label: const Text('Google login'),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: Text(
            currentUser.label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Sign out',
          onPressed: onSignOut,
          icon: const Icon(Icons.logout_outlined),
        ),
      ],
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.error.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: colorScheme.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealFilterControls extends StatelessWidget {
  const _MealFilterControls({
    required this.activeMealType,
    required this.showAllMenus,
    required this.onShowCurrentMeal,
    required this.onShowAllMenus,
  });

  final MealType activeMealType;
  final bool showAllMenus;
  final VoidCallback onShowCurrentMeal;
  final VoidCallback onShowAllMenus;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentMealLabel = '${activeMealType.koLabel} 메뉴';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: showAllMenus ? onShowCurrentMeal : null,
                icon: const Icon(Icons.schedule_outlined),
                label: Text(currentMealLabel),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: showAllMenus ? null : onShowAllMenus,
                icon: const Icon(Icons.restaurant_menu_outlined),
                label: const Text('모든 메뉴 보기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMealSection extends StatelessWidget {
  const _EmptyMealSection({
    required this.activeMealType,
    required this.onShowAllMenus,
  });

  final MealType activeMealType;
  final VoidCallback onShowAllMenus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event_busy_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${activeMealType.koLabel} 메뉴가 없습니다',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '다른 시간대에 먹은 메뉴를 합산하려면 모든 메뉴를 확인해 주세요.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onShowAllMenus,
              icon: const Icon(Icons.restaurant_menu_outlined),
              label: const Text('모든 메뉴 보기'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({
    required this.date,
    required this.cafeteriaCount,
    required this.menuCount,
  });

  final String date;
  final int cafeteriaCount;
  final int menuCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.22)),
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
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeaderBadge(label: '식당 $cafeteriaCount곳'),
                      _HeaderBadge(label: '메뉴 $menuCount개'),
                    ],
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

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SelectionGuide extends StatelessWidget {
  const _SelectionGuide({
    required this.selectedCount,
    required this.selectedCalories,
  });

  final int selectedCount;
  final double selectedCalories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasSelection = selectedCount > 0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: hasSelection
            ? colorScheme.secondaryContainer.withValues(alpha: 0.72)
            : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              hasSelection
                  ? Icons.check_circle_outline
                  : Icons.touch_app_outlined,
              color: hasSelection
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasSelection
                    ? '선택한 메뉴 $selectedCount개 · 약 ${selectedCalories.round()} kcal'
                    : '먹을 메뉴를 선택해 주세요',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: hasSelection
                      ? colorScheme.onSecondaryContainer
                      : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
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
    required this.onOpenDetail,
  });

  final CafeteriaMenuGroup group;
  final Set<int> selectedMenuIds;
  final ValueChanged<MenuSummary> onToggle;
  final ValueChanged<MenuSummary> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedMenus = group.menus.toList(growable: false)
      ..sort(_compareMenusByMealTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                group.cafeteria.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${group.menus.length}개 메뉴',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final menu in sortedMenus)
          _MenuCard(
            menu: menu,
            isSelected: selectedMenuIds.contains(menu.id),
            onToggle: () => onToggle(menu),
            onOpenDetail: () => onOpenDetail(menu),
          ),
      ],
    );
  }
}

int _compareMenusByMealTime(MenuSummary a, MenuSummary b) {
  final mealTypeComparison = a.mealType.sortOrder.compareTo(
    b.mealType.sortOrder,
  );
  if (mealTypeComparison != 0) {
    return mealTypeComparison;
  }

  return a.id.compareTo(b.id);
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
    required this.onOpenDetail,
  });

  final MenuSummary menu;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final allergyWarnings = AllergyWarningDetector.detect(menu.rawMenuText);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
      elevation: isSelected ? 1 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: Checkbox(
                  value: isSelected,
                  onChanged: (_) => onToggle(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _MetaPill(
                          icon: Icons.restaurant_outlined,
                          label: menu.mealType.koLabel,
                        ),
                        _MetaPill(
                          icon: Icons.local_fire_department_outlined,
                          label: '${menu.nutrition.caloriesKcal.round()} kcal',
                        ),
                        _MetaPill(
                          icon: Icons.fitness_center_outlined,
                          label: '단백질 ${menu.nutrition.proteinG.round()} g',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(menu.rawMenuText, style: theme.textTheme.bodyMedium),
                    if (allergyWarnings.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _AllergyWarningLine(warnings: allergyWarnings),
                    ],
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllergyWarningLine extends StatelessWidget {
  const _AllergyWarningLine({required this.warnings});

  final List<AllergyWarning> warnings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final labels = warnings.map((warning) => warning.label).join(', ');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 17,
              color: colorScheme.error,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '알레르기 주의 후보: $labels',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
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

class _BottomSummaryBar extends StatelessWidget {
  const _BottomSummaryBar({
    required this.selectedCount,
    required this.selectedCalories,
    required this.onOpenSummary,
  });

  final int selectedCount;
  final double selectedCalories;
  final VoidCallback? onOpenSummary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      elevation: 8,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedCount == 0 ? '아직 선택 없음' : '$selectedCount개 선택됨',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedCount == 0
                        ? '메뉴를 선택하면 요약을 볼 수 있어요'
                        : '예상 ${selectedCalories.round()} kcal',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onOpenSummary,
              icon: const Icon(Icons.summarize_outlined),
              label: const Text('선택 메뉴 요약 보기'),
            ),
          ],
        ),
      ),
    );
  }
}
