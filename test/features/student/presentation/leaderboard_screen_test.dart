import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecoquest/features/student/presentation/leaderboard_screen.dart';
import 'package:ecoquest/features/student/providers/student_providers.dart';
import 'package:ecoquest/features/student/data/leaderboard_repository.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';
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

  final testEntries = [
    LeaderboardEntry(
      studentId: 'stu_1',
      nama: 'Andi Wijaya',
      totalXp: 1450,
      streakTumbler: 10,
      rank: 1,
    ),
    LeaderboardEntry(
      studentId: 'stu_2',
      nama: 'Sarah Maulida',
      totalXp: 1240,
      streakTumbler: 5,
      rank: 2,
    ),
    LeaderboardEntry(
      studentId: 'stu_3',
      nama: 'David Lim',
      totalXp: 1180,
      streakTumbler: 3,
      rank: 3,
    ),
    LeaderboardEntry(
      studentId: 'student_001',
      nama: 'Budi Santoso',
      totalXp: 340,
      streakTumbler: 7,
      rank: 4,
    ),
  ];

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        studentProvider.overrideWith(
          (ref) => Stream.value(testStudent),
        ),
        leaderboardProvider('8B').overrideWith(
          (ref) => Stream.value(testEntries),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LeaderboardScreen(),
      ),
    );
  }

  testWidgets('shows list of students', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Andi Wijaya'), findsOneWidget);
    expect(find.text('Sarah Maulida'), findsOneWidget);
  });

  testWidgets('top student shows rank #1', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('#1'), findsWidgets);
  });

  testWidgets('shows XP values', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.textContaining('1450'), findsWidgets);
  });

  testWidgets('bottom nav has 3 items with Rankings active',
      (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Rankings'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });
}
