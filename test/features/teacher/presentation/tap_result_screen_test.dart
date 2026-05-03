import 'package:ecoquest/features/shared/models/student_model.dart';
import 'package:ecoquest/features/teacher/data/tap_result.dart';
import 'package:ecoquest/features/teacher/presentation/tap_result_screen.dart';
import 'package:ecoquest/features/teacher/providers/teacher_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _testStudent = StudentModel(
  id: 'student_1',
  uidNfc: 'A3F2B1C9',
  nama: 'Andi Pratama',
  kelas: '8B',
  role: 'student',
  totalXp: 60,
  level: 1,
  streakTumbler: 4,
  streakLastDate: DateTime(2026, 5, 3),
  photoUrl: null,
  isActive: true,
);

Widget buildTestWidget(TapResult result) {
  return ProviderScope(
    overrides: [
      tapResultProvider.overrideWith((ref) => result),
    ],
    child: const MaterialApp(home: TapResultScreen()),
  );
}

void main() {
  group('TapResultScreen', () {
    group('success state', () {
      testWidgets('shows student name on success', (tester) async {
        final result = TapSuccess(
          student: _testStudent,
          xpEarned: 10,
          newStreak: 4,
          milestoneBonus: 0,
        );

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.text('Andi Pratama'), findsOneWidget);
      });

      testWidgets('shows student class on success', (tester) async {
        final result = TapSuccess(
          student: _testStudent,
          xpEarned: 10,
          newStreak: 4,
          milestoneBonus: 0,
        );

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.text('8B'), findsOneWidget);
      });

      testWidgets('shows XP earned on success', (tester) async {
        final result = TapSuccess(
          student: _testStudent,
          xpEarned: 10,
          newStreak: 4,
          milestoneBonus: 0,
        );

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.text('+10 XP'), findsOneWidget);
      });

      testWidgets('shows streak info on success', (tester) async {
        final result = TapSuccess(
          student: _testStudent,
          xpEarned: 10,
          newStreak: 4,
          milestoneBonus: 0,
        );

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.textContaining('4'), findsWidgets);
      });

      testWidgets('shows milestone bonus badge when milestoneBonus > 0',
          (tester) async {
        final result = TapSuccess(
          student: _testStudent,
          xpEarned: 10,
          newStreak: 7,
          milestoneBonus: 50,
        );

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.textContaining('+50'), findsOneWidget);
      });

      testWidgets('shows Scan Another Card button', (tester) async {
        final result = TapSuccess(
          student: _testStudent,
          xpEarned: 10,
          newStreak: 4,
          milestoneBonus: 0,
        );

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.text('Scan Another'), findsOneWidget);
      });
    });

    group('duplicate state', () {
      testWidgets('shows student name on duplicate', (tester) async {
        final result = TapDuplicate(student: _testStudent);

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.text('Andi Pratama'), findsOneWidget);
      });

      testWidgets('shows sudah mencatat message on duplicate', (tester) async {
        final result = TapDuplicate(student: _testStudent);

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.textContaining('Sudah mencatat'), findsOneWidget);
      });
    });

    group('cardNotFound state', () {
      testWidgets('shows kartu tidak terdaftar on cardNotFound', (tester) async {
        final result = TapCardNotFound();

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.textContaining('Kartu tidak terdaftar'), findsOneWidget);
      });

      testWidgets('shows Coba Lagi button on cardNotFound', (tester) async {
        final result = TapCardNotFound();

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.text('Coba Lagi'), findsOneWidget);
      });
    });

    group('cardDisabled state', () {
      testWidgets('shows kartu dinonaktifkan on cardDisabled', (tester) async {
        final result = TapCardDisabled();

        await tester.pumpWidget(buildTestWidget(result));

        expect(find.textContaining('Kartu dinonaktifkan'), findsOneWidget);
      });
    });

    group('null result state', () {
      testWidgets('shows loading/empty state when result is null',
          (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tapResultProvider.overrideWith((ref) => null),
            ],
            child: const MaterialApp(home: TapResultScreen()),
          ),
        );

        expect(find.text('Andi Pratama'), findsNothing);
      });
    });
  });
}
