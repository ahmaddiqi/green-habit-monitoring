import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest/data/seed/seed_definitions.dart';

void main() {
  group('Seed students — structural validation', () {
    test('exactly 20 students in seed list', () {
      expect(seedStudents.length, equals(20));
    });

    test('all students have required fields', () {
      for (final s in seedStudents) {
        expect(s['uid_nfc'], isA<String>(), reason: 'uid_nfc missing in $s');
        expect(s['nama'], isA<String>(), reason: 'nama missing in $s');
        expect(s['kelas'], isA<String>(), reason: 'kelas missing in $s');
        expect(s['total_xp'], isA<int>(), reason: 'total_xp missing in $s');
        expect(
          s['streak_tumbler'],
          isA<int>(),
          reason: 'streak_tumbler missing in $s',
        );
      }
    });

    test('all NFC UIDs are unique (no duplicates)', () {
      final uids = seedStudents.map((s) => s['uid_nfc'] as String).toList();
      final uniqueUids = uids.toSet();
      expect(uniqueUids.length, equals(uids.length));
    });

    test('all student document IDs are unique', () {
      final ids = seedStudents.map((s) => s['id'] as String).toList();
      final uniqueIds = ids.toSet();
      expect(uniqueIds.length, equals(ids.length));
    });

    test('all students have is_active == true', () {
      for (final s in seedStudents) {
        expect(s['is_active'], isTrue, reason: 'is_active should be true in $s');
      }
    });

    test('student entries have role == "student"', () {
      for (final s in seedStudents) {
        expect(s['role'], equals('student'), reason: 'role wrong in $s');
      }
    });
  });

  group('Seed teachers — structural validation', () {
    test('exactly 3 teachers in seed list', () {
      expect(seedTeachers.length, equals(3));
    });

    test('teacher entries have role == "teacher"', () {
      for (final t in seedTeachers) {
        expect(t['role'], equals('teacher'), reason: 'role wrong in $t');
      }
    });

    test('all teachers have email and password', () {
      for (final t in seedTeachers) {
        expect(t['email'], isA<String>());
        expect(t['password'], isA<String>());
      }
    });

    test('teacher emails are unique', () {
      final emails =
          seedTeachers.map((t) => t['email'] as String).toSet().toList();
      expect(emails.length, equals(seedTeachers.length));
    });
  });
}
