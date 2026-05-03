import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';
import 'package:ecoquest/features/teacher/providers/teacher_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SelectActionScreen extends ConsumerWidget {
  const SelectActionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select Action', style: AppText.h1()),
                    const SizedBox(height: 8),
                    Text(
                      'Choose a sustainable action to award points to students via NFC scan.',
                      style: AppText.bodyLg(color: AppColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    _ActionGrid(),
                    const SizedBox(height: 24),
                    _ReadyToScanBanner(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(color: AppColors.surfaceVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Text(
            'Teacher Portal',
            style: AppText.labelCaps(color: AppColors.primaryContainer),
          ),
          const Spacer(),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryContainer),
              color: AppColors.surfaceContainerLow,
            ),
            child: const Icon(
              Icons.person,
              size: 18,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionGrid extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: ActionType.values.map((action) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _ActionCard(actionType: action),
        );
      }).toList(),
    );
  }
}

class _ActionCard extends ConsumerStatefulWidget {
  const _ActionCard({required this.actionType});
  final ActionType actionType;

  @override
  ConsumerState<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends ConsumerState<_ActionCard> {
  bool _hovered = false;

  Color get _actionColor {
    switch (widget.actionType) {
      case ActionType.bawaTumbler:
        return AppColors.primaryContainer;
      case ActionType.sampahOrganik:
        return AppColors.secondaryContainer;
      case ActionType.matikanListrik:
        return AppColors.tertiaryContainer;
    }
  }

  IconData get _actionIcon {
    switch (widget.actionType) {
      case ActionType.bawaTumbler:
        return Icons.water_drop;
      case ActionType.sampahOrganik:
        return Icons.compost;
      case ActionType.matikanListrik:
        return Icons.electric_bolt;
    }
  }

  String get _actionDescription {
    switch (widget.actionType) {
      case ActionType.bawaTumbler:
        return 'Student brought a reusable water bottle.';
      case ActionType.sampahOrganik:
        return 'Properly disposed of organic waste.';
      case ActionType.matikanListrik:
        return 'Turned off lights/fans when leaving.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          ref.read(selectedActionProvider.notifier).state = widget.actionType;
          context.push('/teacher/scan');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? AppColors.shadowGreen
                    : AppColors.shadowAmbient,
                blurRadius: _hovered ? 30 : 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hovered
                      ? _actionColor.withValues(alpha: 0.2)
                      : AppColors.surfaceContainerLow,
                ),
                child: Icon(
                  _actionIcon,
                  size: 32,
                  color: _actionColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.actionType.label,
                      style: AppText.h3(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _actionDescription,
                      style:
                          AppText.bodySm(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _actionColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 14, color: _actionColor),
                    const SizedBox(width: 2),
                    Text(
                      '+${widget.actionType.xp} XP',
                      style: AppText.labelCaps(color: _actionColor),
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

class _ReadyToScanBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.outlineVariant,
          style: BorderStyle.solid,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerLowest,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowAmbient,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.contactless,
              size: 48,
              color: AppColors.primaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text('Ready to Scan', style: AppText.h3()),
          const SizedBox(height: 8),
          Text(
            'Select an action above, then tap a student\'s NFC card to award points instantly.',
            style: AppText.bodyMd(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
