import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/features/shared/models/action_log_model.dart';

void main() {
  group('ActionLogModel', () {
    final testTimestamp = DateTime(2026, 5, 3, 14, 30, 0);

    test('fromMap creates correct object', () {
      final data = {
        'student_id': 'stu001',
        'uid_nfc': 'nfc-abc-123',
        'action_type': 'bawa_tumbler',
        'xp_earned': 10,
        'timestamp': testTimestamp,
        'teacher_id': 'teacher001',
        'date_key': '2026-05-03',
        'status': 'success',
      };

      final log = ActionLogModel.fromMap('log001', data);

      expect(log.id, equals('log001'));
      expect(log.studentId, equals('stu001'));
      expect(log.uidNfc, equals('nfc-abc-123'));
      expect(log.actionType, equals(ActionType.bawaTumbler));
      expect(log.xpEarned, equals(10));
      expect(log.timestamp, equals(testTimestamp));
      expect(log.teacherId, equals('teacher001'));
      expect(log.dateKey, equals('2026-05-03'));
      expect(log.status, equals(TapStatus.success));
    });

    test('fromMap handles sampah_organik action type', () {
      final data = {
        'student_id': 'stu001',
        'uid_nfc': 'nfc-abc-123',
        'action_type': 'sampah_organik',
        'xp_earned': 5,
        'timestamp': testTimestamp,
        'teacher_id': 'teacher001',
        'date_key': '2026-05-03',
        'status': 'duplicate',
      };

      final log = ActionLogModel.fromMap('log002', data);
      expect(log.actionType, equals(ActionType.sampahOrganik));
      expect(log.status, equals(TapStatus.duplicate));
    });

    test('fromMap handles matikan_listrik action type', () {
      final data = {
        'student_id': 'stu001',
        'uid_nfc': 'nfc-abc-123',
        'action_type': 'matikan_listrik',
        'xp_earned': 8,
        'timestamp': testTimestamp,
        'teacher_id': 'teacher001',
        'date_key': '2026-05-03',
        'status': 'success',
      };

      final log = ActionLogModel.fromMap('log003', data);
      expect(log.actionType, equals(ActionType.matikanListrik));
    });

    test('dateKey format is yyyy-MM-dd', () {
      final data = {
        'student_id': 'stu001',
        'uid_nfc': 'nfc-abc-123',
        'action_type': 'bawa_tumbler',
        'xp_earned': 10,
        'timestamp': testTimestamp,
        'teacher_id': 'teacher001',
        'date_key': '2026-05-03',
        'status': 'success',
      };

      final log = ActionLogModel.fromMap('log001', data);
      // Verify dateKey format matches yyyy-MM-dd pattern
      final dateKeyPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      expect(dateKeyPattern.hasMatch(log.dateKey), isTrue);
      expect(log.dateKey, equals('2026-05-03'));
    });

    test('toMap returns correct map', () {
      final log = ActionLogModel(
        id: 'log001',
        studentId: 'stu001',
        uidNfc: 'nfc-abc-123',
        actionType: ActionType.bawaTumbler,
        xpEarned: 10,
        timestamp: testTimestamp,
        teacherId: 'teacher001',
        dateKey: '2026-05-03',
        status: TapStatus.success,
      );

      final map = log.toMap();
      expect(map['student_id'], equals('stu001'));
      expect(map['action_type'], equals('bawa_tumbler'));
      expect(map['xp_earned'], equals(10));
      expect(map['status'], equals('success'));
    });

    test('all TapStatus values are handled', () {
      expect(TapStatus.success.name, equals('success'));
      expect(TapStatus.duplicate.name, equals('duplicate'));
      expect(TapStatus.cardNotFound.name, equals('cardNotFound'));
      expect(TapStatus.cardDisabled.name, equals('cardDisabled'));
    });
  });
}
