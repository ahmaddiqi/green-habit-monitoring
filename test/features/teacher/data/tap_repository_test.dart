import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/features/teacher/data/tap_repository.dart';
import 'package:ecoquest/features/teacher/data/tap_result.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late TapRepository repository;

  // Fixed "now" for deterministic tests: 2026-05-03
  final fixedNow = DateTime(2026, 5, 3, 10, 0, 0);
  final fixedYesterday = DateTime(2026, 5, 2);

  const teacherId = 'teacher_001';
  const nfcUid = 'A3F2B1C9';

  Future<void> seedStudent({
    required String id,
    required String uidNfc,
    bool isActive = true,
    int totalXp = 50,
    int streakTumbler = 0,
    DateTime? streakLastDate,
  }) async {
    await fakeFirestore.collection('students').doc(id).set({
      'uid_nfc': uidNfc,
      'nama': 'Test Student',
      'kelas': '8B',
      'role': 'student',
      'total_xp': totalXp,
      'level': 1,
      'streak_tumbler': streakTumbler,
      'streak_last_date':
          streakLastDate != null ? Timestamp.fromDate(streakLastDate) : null,
      'photo_url': null,
      'is_active': isActive,
    });
  }

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    repository = TapRepository(
      firestore: fakeFirestore,
      now: () => fixedNow,
    );
  });

  group('recordTap', () {
    test('returns TapCardNotFound when no student has matching uid_nfc',
        () async {
      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapCardNotFound>());
    });

    test('returns TapCardDisabled when student.isActive == false', () async {
      await seedStudent(id: 'student_1', uidNfc: nfcUid, isActive: false);

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapCardDisabled>());
    });

    test('returns TapDuplicate when action_log exists for today', () async {
      await seedStudent(id: 'student_1', uidNfc: nfcUid);

      await fakeFirestore.collection('action_logs').add({
        'student_id': 'student_1',
        'uid_nfc': nfcUid,
        'action_type': 'bawa_tumbler',
        'xp_earned': 10,
        'timestamp': Timestamp.fromDate(fixedNow),
        'teacher_id': teacherId,
        'date_key': '2026-05-03',
        'status': 'success',
      });

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapDuplicate>());
      final dup = result as TapDuplicate;
      expect(dup.student.nama, 'Test Student');
    });

    test('returns TapSuccess with correct xpEarned', () async {
      await seedStudent(id: 'student_1', uidNfc: nfcUid, totalXp: 50);

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.sampahOrganik,
        teacherId: teacherId,
      );

      expect(result, isA<TapSuccess>());
      final success = result as TapSuccess;
      expect(success.xpEarned, 5);
      expect(success.student.nama, 'Test Student');
    });

    test('increments streak when yesterday streak exists (bawaTumbler)',
        () async {
      await seedStudent(
        id: 'student_1',
        uidNfc: nfcUid,
        streakTumbler: 3,
        streakLastDate: fixedYesterday,
      );

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapSuccess>());
      final success = result as TapSuccess;
      expect(success.newStreak, 4);
    });

    test('resets streak to 1 when gap > 1 day (bawaTumbler)', () async {
      final twoDaysAgo = DateTime(2026, 5, 1);
      await seedStudent(
        id: 'student_1',
        uidNfc: nfcUid,
        streakTumbler: 5,
        streakLastDate: twoDaysAgo,
      );

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapSuccess>());
      final success = result as TapSuccess;
      expect(success.newStreak, 1);
    });

    test('resets streak to 1 when streakLastDate is null (bawaTumbler)',
        () async {
      await seedStudent(
        id: 'student_1',
        uidNfc: nfcUid,
        streakTumbler: 0,
        streakLastDate: null,
      );

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapSuccess>());
      final success = result as TapSuccess;
      expect(success.newStreak, 1);
    });

    test('adds milestone bonus XP when streak reaches 7', () async {
      await seedStudent(
        id: 'student_1',
        uidNfc: nfcUid,
        streakTumbler: 6,
        streakLastDate: fixedYesterday,
      );

      final result = await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.bawaTumbler,
        teacherId: teacherId,
      );

      expect(result, isA<TapSuccess>());
      final success = result as TapSuccess;
      expect(success.newStreak, 7);
      expect(success.milestoneBonus, 50);
    });

    test('updates student total_xp in Firestore on success', () async {
      await seedStudent(id: 'student_1', uidNfc: nfcUid, totalXp: 50);

      await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.sampahOrganik,
        teacherId: teacherId,
      );

      final doc =
          await fakeFirestore.collection('students').doc('student_1').get();
      expect(doc.data()!['total_xp'], 55);
    });

    test('creates action_log document on success', () async {
      await seedStudent(id: 'student_1', uidNfc: nfcUid);

      await repository.recordTap(
        uidNfc: nfcUid,
        actionType: ActionType.sampahOrganik,
        teacherId: teacherId,
      );

      final logs = await fakeFirestore
          .collection('action_logs')
          .where('student_id', isEqualTo: 'student_1')
          .get();
      expect(logs.docs, hasLength(1));
      expect(logs.docs.first.data()['date_key'], '2026-05-03');
    });
  });
}
