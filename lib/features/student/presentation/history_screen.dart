import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';
import 'package:ecoquest/features/shared/models/action_log_model.dart';
import 'package:ecoquest/features/student/providers/student_providers.dart';
import 'package:ecoquest/features/student/presentation/widgets/custom_bottom_nav.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  static const _ambientShadow = BoxShadow(
    color: AppColors.shadowAmbient,
    blurRadius: 20,
    offset: Offset(0, 4),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentProvider);
    final logsAsync = ref.watch(actionLogsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: logsAsync.when(
                  data: (logs) => _buildContent(
                    context,
                    logs,
                    studentAsync.value?.streakTumbler ?? 0,
                  ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error loading history',
                      style: AppText.bodyMd(color: AppColors.error),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomBottomNav(
              currentIndex: 1,
              onTap: (index) {
                if (index == 0) context.go('/student');
                if (index == 2) context.go('/student/leaderboard');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 64 + MediaQuery.of(context).padding.top,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        left: 16,
        right: 16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [_ambientShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryContainer.withValues(alpha: 0.2),
                width: 2,
              ),
              color: AppColors.surfaceContainer,
            ),
            child: const Icon(
              Icons.person,
              color: AppColors.onSurfaceVariant,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'EcoQuest',
            style: AppText.h3(color: AppColors.primaryContainer),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppColors.primaryContainer,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<ActionLogModel> logs,
    int streak,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(streak),
          const SizedBox(height: 32),
          _buildActivityMap(logs),
          const SizedBox(height: 24),
          _buildRecentActions(logs),
        ],
      ),
    );
  }

  Widget _buildHeader(int streak) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('History', style: AppText.h2()),
              const SizedBox(height: 8),
              Text(
                'Review your eco-impact over time.',
                style: AppText.bodyMd(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department,
                color: AppColors.secondaryContainer,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '$streak DAY STREAK',
                style: AppText.labelCaps(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityMap(List<ActionLogModel> logs) {
    final now = DateTime.now();
    final activeDays = <String>{};
    for (final log in logs) {
      if (log.status == TapStatus.success) {
        activeDays.add(log.dateKey);
      }
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: const [_ambientShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Activity Map', style: AppText.h3()),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Last 28 Days',
                  style: AppText.bodySm(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildContributionGrid(now, activeDays),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Less',
                style: AppText.bodySm(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(width: 8),
              _buildLegendDot(AppColors.surfaceVariant.withValues(alpha: 0.5)),
              const SizedBox(width: 4),
              _buildLegendDot(AppColors.primaryContainer.withValues(alpha: 0.2)),
              const SizedBox(width: 4),
              _buildLegendDot(AppColors.primaryContainer.withValues(alpha: 0.6)),
              const SizedBox(width: 4),
              _buildLegendDot(AppColors.primaryContainer),
              const SizedBox(width: 8),
              Text(
                'More',
                style: AppText.bodySm(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildContributionGrid(DateTime now, Set<String> activeDays) {
    const cols = 4;
    const rows = 7;
    final fmt = DateFormat('yyyy-MM-dd');

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(cols, (col) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              children: List.generate(rows, (row) {
                final dayOffset = col * rows + row;
                final day = now.subtract(Duration(days: (cols * rows - 1) - dayOffset));
                final key = fmt.format(day);
                final isActive = activeDays.contains(key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primaryContainer
                          : AppColors.surfaceVariant.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildRecentActions(List<ActionLogModel> logs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recent Green Actions', style: AppText.h3()),
        const SizedBox(height: 24),
        if (logs.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.outlineVariant,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.eco_outlined,
                  size: 48,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  'No actions logged yet',
                  style: AppText.bodyMd(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          )
        else
          ...logs.map((log) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildLogItem(log),
              )),
      ],
    );
  }

  Widget _buildLogItem(ActionLogModel log) {
    final iconData = _iconForAction(log.actionType);
    final iconColor = _colorForAction(log.actionType);
    final iconBg = iconColor.withValues(alpha: 0.1);
    final fmt = DateFormat('MMM d, hh:mm a');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [_ambientShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.actionType.label,
                  style: AppText.bodyMd().copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      fmt.format(log.timestamp),
                      style: AppText.bodySm(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Text(
              '+${log.xpEarned} XP',
              style: AppText.labelCaps(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForAction(ActionType type) {
    switch (type) {
      case ActionType.bawaTumbler:
        return Icons.water_drop;
      case ActionType.sampahOrganik:
        return Icons.recycling;
      case ActionType.matikanListrik:
        return Icons.electric_bolt;
    }
  }

  Color _colorForAction(ActionType type) {
    switch (type) {
      case ActionType.bawaTumbler:
        return AppColors.primaryContainer;
      case ActionType.sampahOrganik:
        return AppColors.secondaryContainer;
      case ActionType.matikanListrik:
        return AppColors.tertiaryContainer;
    }
  }
}
