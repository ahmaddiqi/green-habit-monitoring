import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';
import 'package:ecoquest/features/student/providers/student_providers.dart';
import 'package:ecoquest/features/student/presentation/widgets/custom_bottom_nav.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, this.onNavTap});

  final ValueChanged<int>? onNavTap;

  static const _ambientShadow = BoxShadow(
    color: AppColors.shadowAmbient,
    blurRadius: 20,
    offset: Offset(0, 4),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: studentAsync.when(
                  data: (student) => _buildContent(context, student, ref),
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error loading data',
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
              currentIndex: 0,
              onTap: (index) {
                if (onNavTap != null) {
                  onNavTap!(index);
                  return;
                }
                if (index == 1) context.go('/student/history');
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryContainer,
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
          Text(
            'EcoQuest',
            style: AppText.h3(color: AppColors.primaryContainer),
          ),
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
    StudentModel student,
    WidgetRef ref,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDashboardHeader(student),
          const SizedBox(height: 24),
          _buildBentoGrid(context, student),
        ],
      ),
    );
  }

  Widget _buildDashboardHeader(StudentModel student) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: AppText.bodyMd(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                student.nama,
                style: AppText.h2(),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surfaceVariant),
            boxShadow: const [_ambientShadow],
          ),
          child: Column(
            children: [
              Text(
                'Level',
                style: AppText.labelCaps(color: AppColors.primaryContainer),
              ),
              const SizedBox(height: 4),
              Text(
                '${student.level}',
                style: AppText.h2(color: AppColors.primaryContainer),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBentoGrid(BuildContext context, StudentModel student) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildXpCard(student)),
            const SizedBox(width: 16),
            Expanded(child: _buildRankCard(student)),
          ],
        ),
        const SizedBox(height: 16),
        _buildStreakCard(student),
        const SizedBox(height: 16),
        _buildQuickActionCard(context),
      ],
    );
  }

  Widget _buildXpCard(StudentModel student) {
    return Container(
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [_ambientShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.stars,
                color: AppColors.primaryContainer,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                'Total XP',
                style: AppText.bodySm(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${student.totalXp}',
            style: AppText.h1().copyWith(
              fontSize: 48,
              height: 1,
              letterSpacing: -1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankCard(StudentModel student) {
    return Container(
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [_ambientShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events,
                color: AppColors.secondaryContainer,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                'Class Rank',
                style: AppText.bodySm(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '#',
                style: AppText.h3(color: AppColors.secondaryContainer),
              ),
              Text(
                '4',
                style: AppText.h1().copyWith(
                  fontSize: 48,
                  height: 1,
                  letterSpacing: -1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(StudentModel student) {
    final streakGoal = 10;
    final progress = (student.streakTumbler / streakGoal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
        boxShadow: const [_ambientShadow],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceContainerHigh,
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: AppColors.tertiary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tumbler Streak', style: AppText.h3()),
                    Text(
                      'Daily hydration habit',
                      style: AppText.bodySm(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDCC5),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      size: 18,
                      color: Color(0xFF713700),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${student.streakTumbler} Days',
                      style: AppText.labelCaps(
                        color: const Color(0xFF713700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildProgressBar(progress),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0',
                style: AppText.bodySm(color: AppColors.onSurfaceVariant),
              ),
              Text(
                '$streakGoal for next badge',
                style: AppText.bodySm(color: AppColors.primaryContainer)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double progress) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(9999),
          ),
          padding: const EdgeInsets.all(4),
          child: Stack(
            children: [
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FractionallySizedBox(
                      heightFactor: 0.4,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(9999),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActionCard(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Text(
              'Quick Action',
              style: AppText.labelCaps(color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Log Reusable Cup',
            style: AppText.h3(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Earn XP to level up!',
            style: AppText.bodySm(color: Colors.white.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black.withValues(alpha: 0.2),
                    width: 3,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.photo_camera,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Scan Code',
                    style: AppText.bodyMd(color: AppColors.primary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
