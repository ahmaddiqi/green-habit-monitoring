import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';
import 'package:ecoquest/core/widgets/tactile_button.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';
import 'package:ecoquest/features/teacher/data/tap_result.dart';
import 'package:ecoquest/features/teacher/providers/teacher_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TapResultScreen extends ConsumerWidget {
  const TapResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(tapResultProvider);

    if (result == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: switch (result) {
              TapSuccess() => _SuccessBody(result: result),
              TapDuplicate() => _DuplicateBody(result: result),
              TapCardNotFound() => _ErrorBody(
                  message: 'Kartu tidak terdaftar',
                  subtitle: 'NFC card not found in the system.',
                  iconColor: AppColors.error,
                ),
              TapCardDisabled() => _ErrorBody(
                  message: 'Kartu dinonaktifkan',
                  subtitle: 'This card has been deactivated.',
                  iconColor: AppColors.secondary,
                ),
            },
          ),
        ),
      ),
    );
  }
}

class _SuccessBody extends StatelessWidget {
  const _SuccessBody({required this.result});
  final TapSuccess result;

  @override
  Widget build(BuildContext context) {
    final student = result.student;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.surfaceContainerLowest,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowGreen,
                blurRadius: 30,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.check_circle,
            color: AppColors.onPrimary,
            size: 64,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '+${result.xpEarned} XP',
          style: AppText.h1(color: AppColors.primary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _StudentCard(
          student: student,
          newStreak: result.newStreak,
          milestoneBonus: result.milestoneBonus,
        ),
        const SizedBox(height: 32),
        TactileButton(
          label: 'Scan Another',
          onTap: () => context.go('/teacher/scan'),
          icon: Icons.arrow_forward,
          width: double.infinity,
        ),
        const SizedBox(height: 12),
        _OutlineButton(
          label: 'Change Action',
          onTap: () => context.go('/teacher'),
        ),
      ],
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.student,
    required this.newStreak,
    required this.milestoneBonus,
  });

  final StudentModel student;
  final int newStreak;
  final int milestoneBonus;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowAmbient,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.surfaceContainer,
                width: 4,
              ),
              color: AppColors.surfaceContainerLow,
            ),
            child: Icon(
              Icons.person,
              size: 48,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text(student.nama, style: AppText.h3()),
          const SizedBox(height: 4),
          Text(student.kelas, style: AppText.bodyMd(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 16),
          Divider(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          if (newStreak > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: AppColors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Streak: $newStreak hari!',
                    style: AppText.labelCaps(
                      color: AppColors.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          if (milestoneBonus > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                '+$milestoneBonus XP Bonus! Streak $newStreak hari!',
                style: AppText.labelCaps(color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DuplicateBody extends StatelessWidget {
  const _DuplicateBody({required this.result});
  final TapDuplicate result;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.secondaryContainer,
              width: 3,
            ),
          ),
          child: Icon(
            Icons.warning_amber_rounded,
            color: AppColors.secondary,
            size: 56,
          ),
        ),
        const SizedBox(height: 24),
        Text(result.student.nama, style: AppText.h3()),
        const SizedBox(height: 8),
        Text(
          'Sudah mencatat aksi ini hari ini.',
          style: AppText.bodyLg(color: AppColors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        TactileButton(
          label: 'Scan Another',
          onTap: () => context.go('/teacher/scan'),
          width: double.infinity,
        ),
        const SizedBox(height: 12),
        _OutlineButton(
          label: 'Change Action',
          onTap: () => context.go('/teacher'),
        ),
      ],
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({
    required this.message,
    required this.subtitle,
    required this.iconColor,
  });

  final String message;
  final String subtitle;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: iconColor.withValues(alpha: 0.3), width: 3),
          ),
          child: Icon(
            Icons.cancel_outlined,
            color: iconColor,
            size: 56,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          message,
          style: AppText.h3(color: iconColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: AppText.bodyLg(color: AppColors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        TactileButton(
          label: 'Coba Lagi',
          onTap: () => context.go('/teacher/scan'),
          width: double.infinity,
        ),
        const SizedBox(height: 12),
        _OutlineButton(
          label: 'Change Action',
          onTap: () => context.go('/teacher'),
        ),
      ],
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.surfaceVariant,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppText.bodyLg(color: AppColors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
