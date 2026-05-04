import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';
import 'package:ecoquest/data/seed/seed_definitions.dart';
import 'package:ecoquest/features/teacher/providers/teacher_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ScanNfcScreen extends ConsumerStatefulWidget {
  const ScanNfcScreen({super.key});

  @override
  ConsumerState<ScanNfcScreen> createState() => _ScanNfcScreenState();
}

class _ScanNfcScreenState extends ConsumerState<ScanNfcScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isScanning = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _startNfcScan());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startNfcScan() async {
    if (!mounted) return;

    setState(() {
      _isScanning = true;
      _errorMessage = null;
    });

    try {
      final tag = await FlutterNfcKit.poll(
        timeout: const Duration(seconds: 30),
      );
      final uid = tag.id;
      await FlutterNfcKit.finish();

      if (!mounted) return;

      final selectedAction = ref.read(selectedActionProvider);
      if (selectedAction == null) {
        if (!mounted) return;
        context.go('/teacher');
        return;
      }

      final repository = ref.read(tapRepositoryProvider);
      final result = await repository.recordTap(
        uidNfc: uid,
        actionType: selectedAction,
        teacherId: 'current_teacher',
      );

      if (!mounted) return;

      ref.read(tapResultProvider.notifier).state = result;
      if (!mounted) return;
      context.go('/teacher/result');
    } on PlatformException catch (e) {
      try {
        await FlutterNfcKit.finish();
      } catch (_) {}
      if (!mounted) return;
      if (e.code == '400' || e.message?.contains('cancel') == true) {
        setState(() => _isScanning = false);
      } else if (e.code == '404' ||
          e.message?.contains('not supported') == true) {
        setState(() {
          _isScanning = false;
          _errorMessage = 'NFC is not supported on this device.';
        });
      } else {
        setState(() {
          _isScanning = false;
          _errorMessage = 'Scan failed. Please try again.';
        });
      }
    } catch (e) {
      try {
        await FlutterNfcKit.finish();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _errorMessage = 'Scan failed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedAction = ref.watch(selectedActionProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, selectedAction?.label ?? 'Select Action'),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.4,
                      child: Center(
                        child: Container(
                          width: 500,
                          height: 500,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.surfaceContainer,
                                AppColors.surfaceContainerLowest,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 32),
                        _buildNfcAnimation(),
                        const SizedBox(height: 48),
                        Text(
                          'Ready to Scan',
                          style: AppText.h2(),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48),
                          child: Text(
                            'Tap your card against the back of the phone.',
                            style: AppText.bodyLg(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _errorMessage!,
                              style: AppText.bodySm(color: AppColors.error),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: _buildManualEntryButton(context),
                        ),
                        if (kDebugMode) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                            child: _buildDebugSimulator(context),
                          ),
                        ],
                      ],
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

  Widget _buildHeader(BuildContext context, String actionLabel) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(color: AppColors.surfaceVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go('/teacher'),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
              ),
              child: Icon(
                Icons.close,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'LOGGING ACTION',
                  style: AppText.labelCaps(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  actionLabel,
                  style: AppText.h3(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildNfcAnimation() {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: SizedBox(
        width: 320,
        height: 320,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer.withValues(alpha: 0.1),
              ),
            ),
            Container(
              width: 256,
              height: 256,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer.withValues(alpha: 0.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryContainer.withValues(alpha: 0.1),
                    blurRadius: 40,
                  ),
                ],
              ),
            ),
            Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer.withValues(alpha: 0.3),
              ),
            ),
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                border: Border.all(
                  color: AppColors.surfaceContainerLowest,
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 40,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Icon(
                Icons.nfc,
                color: AppColors.onPrimary,
                size: 64,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simulateTap(String uidNfc) async {
    if (!mounted) return;
    setState(() {
      _isScanning = true;
      _errorMessage = null;
    });

    final selectedAction = ref.read(selectedActionProvider);
    if (selectedAction == null) {
      if (!mounted) return;
      context.go('/teacher');
      return;
    }

    final repository = ref.read(tapRepositoryProvider);
    final result = await repository.recordTap(
      uidNfc: uidNfc,
      actionType: selectedAction,
      teacherId: 'teacher_001',
    );

    if (!mounted) return;
    ref.read(tapResultProvider.notifier).state = result;
    context.go('/teacher/result');
  }

  Widget _buildDebugSimulator(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B2631).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1B2631).withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.bug_report, size: 14, color: Color(0xFF944A00)),
                const SizedBox(width: 6),
                Text(
                  'DEBUG — SIMULASI NFC TAP',
                  style: AppText.labelCaps(color: const Color(0xFF944A00)),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0x261B2631)),
          ...seedStudents.take(6).map((s) {
            return InkWell(
              onTap: () => _simulateTap(s['uid_nfc'] as String),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (s['nama'] as String)[0],
                          style: AppText.labelCaps(color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s['nama'] as String, style: AppText.bodySm()),
                          Text(
                            '${s['kelas']} · UID: ${s['uid_nfc']}',
                            style: AppText.labelCaps(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.nfc, size: 18, color: AppColors.primary),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildManualEntryButton(BuildContext context) {
    return GestureDetector(
      onTap: _isScanning ? null : _startNfcScan,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.surfaceVariant,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.keyboard,
              color: AppColors.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              _isScanning ? 'Scanning...' : 'Enter ID Manually',
              style: AppText.labelCaps(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
