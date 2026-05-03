import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';

void main() {
  group('StudentModel', () {
    final testDate = DateTime(2026, 5, 3);

    final testStudent = StudentModel(
      id: 'stu001',
      uidNfc: 'nfc-abc-123',
      nama: 'Budi Santoso',
      kelas: '8B',
      role: 'student',
      totalXp: 250,
      level: 3,
      streakTumbler: 5,
      streakLastDate: testDate,
      photoUrl: 'https://example.com/photo.jpg',
      isActive: true,
    );

    test('fromFirestore creates correct object', () {
      final data = {
        'uid_nfc': 'nfc-abc-123',
        'nama': 'Budi Santoso',
        'kelas': '8B',
        'role': 'student',
        'total_xp': 250,
        'level': 3,
        'streak_tumbler': 5,
        'streak_last_date': testDate,
        'photo_url': 'https://example.com/photo.jpg',
        'is_active': true,
      };

      final student = StudentModel.fromMap('stu001', data);

      expect(student.id, equals('stu001'));
      expect(student.uidNfc, equals('nfc-abc-123'));
      expect(student.nama, equals('Budi Santoso'));
      expect(student.kelas, equals('8B'));
      expect(student.role, equals('student'));
      expect(student.totalXp, equals(250));
      expect(student.level, equals(3));
      expect(student.streakTumbler, equals(5));
      expect(student.streakLastDate, equals(testDate));
      expect(student.photoUrl, equals('https://example.com/photo.jpg'));
      expect(student.isActive, isTrue);
    });

    test('fromFirestore handles null streakLastDate', () {
      final data = {
        'uid_nfc': 'nfc-abc-123',
        'nama': 'Budi Santoso',
        'kelas': '8B',
        'role': 'student',
        'total_xp': 0,
        'level': 1,
        'streak_tumbler': 0,
        'streak_last_date': null,
        'photo_url': null,
        'is_active': true,
      };

      final student = StudentModel.fromMap('stu001', data);
      expect(student.streakLastDate, isNull);
      expect(student.photoUrl, isNull);
    });

    test('copyWith changes only specified fields', () {
      final updated = testStudent.copyWith(totalXp: 300, level: 4);

      expect(updated.id, equals(testStudent.id));
      expect(updated.nama, equals(testStudent.nama));
      expect(updated.kelas, equals(testStudent.kelas));
      expect(updated.totalXp, equals(300));
      expect(updated.level, equals(4));
      expect(updated.streakTumbler, equals(testStudent.streakTumbler));
    });

    test('copyWith with no args returns equivalent object', () {
      final copy = testStudent.copyWith();
      expect(copy.id, equals(testStudent.id));
      expect(copy.nama, equals(testStudent.nama));
      expect(copy.totalXp, equals(testStudent.totalXp));
    });

    test('level computed correctly from totalXp (every 100 XP = 1 level)', () {
      expect(StudentModel.computeLevel(0), equals(1));
      expect(StudentModel.computeLevel(99), equals(1));
      expect(StudentModel.computeLevel(100), equals(2));
      expect(StudentModel.computeLevel(199), equals(2));
      expect(StudentModel.computeLevel(200), equals(3));
      expect(StudentModel.computeLevel(500), equals(6));
    });

    test('toMap returns correct map', () {
      final map = testStudent.toMap();
      expect(map['uid_nfc'], equals('nfc-abc-123'));
      expect(map['nama'], equals('Budi Santoso'));
      expect(map['total_xp'], equals(250));
      expect(map['is_active'], isTrue);
    });
  });
}
