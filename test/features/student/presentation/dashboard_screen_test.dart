import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecoquest/features/student/presentation/dashboard_screen.dart';
import 'package:ecoquest/features/student/providers/student_providers.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';
import 'package:ecoquest/features/shared/models/action_log_model.dart';
import 'package:ecoquest/core/theme/app_theme.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final testStudent = StudentModel(
    id: 'student_001',
    uidNfc: 'nfc-001',
    nama: 'Budi Santoso',
    kelas: '8B',
    role: 'student',
    totalXp: 340,
    level: 4,
    streakTumbler: 7,
    streakLastDate: DateTime(2026, 5, 3),
    photoUrl: null,
    isActive: true,
  );

  Widget buildSubject({
    AsyncValue<StudentModel>? studentOverride,
    AsyncValue<List<ActionLogModel>>? logsOverride,
  }) {
    return ProviderScope(
      overrides: [
        studentProvider.overrideWith(
          (ref) => Stream.value(
            studentOverride?.value ?? testStudent,
          ),
        ),
        actionLogsProvider.overrideWith(
          (ref) => Stream.value(logsOverride?.value ?? []),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DashboardScreen(),
      ),
    );
  }

  testWidgets('shows student name', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
  });

  testWidgets('shows totalXp value', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('340'), findsOneWidget);
  });

  testWidgets('shows streak count', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.textContaining('7'), findsWidgets);
  });

  testWidgets('bottom nav has 3 items', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Rankings'), findsOneWidget);
  });

  testWidgets('tapping History nav calls onTap with index 1',
      (tester) async {
    int? tappedIndex;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studentProvider.overrideWith(
            (ref) => Stream.value(testStudent),
          ),
          actionLogsProvider.overrideWith(
            (ref) => Stream.value([]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => DashboardScreen(
              onNavTap: (index) {
                tappedIndex = index;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pump();

    expect(tappedIndex, equals(1));
  });

  testWidgets('shows "Welcome back," greeting', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.textContaining('Welcome back'), findsOneWidget);
  });

  testWidgets('shows level badge', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Level'), findsOneWidget);
  });
}
