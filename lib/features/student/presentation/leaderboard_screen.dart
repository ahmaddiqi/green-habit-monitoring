import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';
import 'package:ecoquest/features/student/data/leaderboard_repository.dart';
import 'package:ecoquest/features/student/providers/student_providers.dart';
import 'package:ecoquest/features/student/presentation/widgets/custom_bottom_nav.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  static const _ambientShadow = BoxShadow(
    color: AppColors.shadowAmbient,
    blurRadius: 20,
    offset: Offset(0, 4),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentProvider);
    final kelas = studentAsync.value?.kelas ?? '8B';
    final leaderboardAsync = ref.watch(leaderboardProvider(kelas));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: leaderboardAsync.when(
                  data: (entries) => _buildContent(
                    context,
                    entries,
                    studentAsync.value?.id,
                    kelas,
                  ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error loading leaderboard',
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
              currentIndex: 2,
              onTap: (index) {
                if (index == 0) context.go('/student');
                if (index == 1) context.go('/student/history');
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceContainer,
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.onSurfaceVariant,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'EcoQuest',
                style: AppText.h3(color: AppColors.primaryContainer),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppColors.onSurfaceVariant,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<LeaderboardEntry> entries,
    String? currentStudentId,
    String kelas,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(kelas),
          const SizedBox(height: 24),
          if (entries.length >= 3) _buildPodium(entries.take(3).toList()),
          const SizedBox(height: 16),
          _buildList(entries, currentStudentId),
        ],
      ),
    );
  }

  Widget _buildHeader(String kelas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Class $kelas', style: AppText.h2()),
        const SizedBox(height: 4),
        Text(
          'Real-time Environmental Impact Ranking',
          style: AppText.bodySm(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildPodium(List<LeaderboardEntry> top3) {
    const podiumOrder = [1, 0, 2];
    final heights = [180.0, 220.0, 160.0];
    final borderColors = [
      AppColors.surfaceContainerHighest,
      AppColors.secondaryContainer,
      const Color(0xFFFFB783),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: podiumOrder.map((idx) {
        final entry = top3[idx];
        final height = heights[idx];
        final borderColor = borderColors[idx];

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                  bottom: Radius.circular(8),
                ),
                border: Border(
                  top: BorderSide(color: borderColor, width: 4),
                ),
                boxShadow: idx == 0
                    ? [
                        BoxShadow(
                          color: AppColors.secondaryContainer.withValues(alpha: 0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : const [_ambientShadow],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (idx == 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                        Icons.workspace_premium,
                        color: AppColors.secondaryContainer,
                        size: 20,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '#${entry.rank}',
                          style: idx == 0
                              ? AppText.h1().copyWith(
                                  fontSize: 32,
                                  color: AppColors.secondaryContainer,
                                  height: 1,
                                )
                              : AppText.h3(color: borderColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.nama,
                          style: AppText.labelCaps(),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.eco,
                              size: idx == 0 ? 18 : 16,
                              color: idx == 0
                                  ? AppColors.secondaryContainer
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${entry.totalXp} XP',
                              style: idx == 0
                                  ? AppText.bodyMd(
                                      color: AppColors.secondaryContainer,
                                    ).copyWith(fontWeight: FontWeight.w700)
                                  : AppText.bodySm(color: AppColors.primary)
                                      .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildList(
    List<LeaderboardEntry> entries,
    String? currentStudentId,
  ) {
    final listEntries = entries.length > 3 ? entries.sublist(3) : [];

    return Column(
      children: listEntries.map((entry) {
        final isCurrentUser = entry.studentId == currentStudentId;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildListItem(entry, isCurrentUser),
        );
      }).toList(),
    );
  }

  Widget _buildListItem(LeaderboardEntry entry, bool isCurrentUser) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.primaryContainer.withValues(alpha: 0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: isCurrentUser
            ? Border.all(
                color: AppColors.primaryContainer.withValues(alpha: 0.3),
              )
            : Border.all(
                color: AppColors.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
        boxShadow: const [_ambientShadow],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '#${entry.rank}',
              style: AppText.labelCaps(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerHigh,
            ),
            child: Center(
              child: Text(
                _initials(entry.nama),
                style: AppText.labelCaps(color: AppColors.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              entry.nama,
              style: AppText.bodyMd().copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (entry.streakTumbler > 0) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department,
                  size: 16,
                  color: AppColors.secondaryContainer,
                ),
                const SizedBox(width: 4),
                Text(
                  '${entry.streakTumbler}',
                  style: AppText.bodySm(color: AppColors.secondaryContainer)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(width: 12),
          ],
          Text(
            '${entry.totalXp} XP',
            style: AppText.bodyMd(color: AppColors.primary)
                .copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
