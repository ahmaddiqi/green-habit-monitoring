import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/features/shared/models/action_log_model.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';
import 'package:ecoquest/features/teacher/data/tap_result.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class TapRepository {
  TapRepository({
    required FirebaseFirestore firestore,
    DateTime Function()? now,
  })  : _firestore = firestore,
        _now = now ?? DateTime.now;

  final FirebaseFirestore _firestore;
  final DateTime Function() _now;

  static String _dateKey(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  Future<TapResult> recordTap({
    required String uidNfc,
    required ActionType actionType,
    required String teacherId,
  }) async {
    final studentsQuery = await _firestore
        .collection('students')
        .where('uid_nfc', isEqualTo: uidNfc)
        .limit(1)
        .get();

    if (studentsQuery.docs.isEmpty) {
      return TapCardNotFound();
    }

    final studentDoc = studentsQuery.docs.first;
    final student = StudentModel.fromFirestore(studentDoc);

    if (!student.isActive) {
      return TapCardDisabled();
    }

    final today = _now();
    final todayKey = _dateKey(today);

    final duplicateQuery = await _firestore
        .collection('action_logs')
        .where('student_id', isEqualTo: student.id)
        .where('action_type', isEqualTo: actionType.id)
        .where('date_key', isEqualTo: todayKey)
        .limit(1)
        .get();

    if (duplicateQuery.docs.isNotEmpty) {
      return TapDuplicate(student: student);
    }

    int newStreak = student.streakTumbler;
    int milestoneBonus = 0;

    if (actionType.hasStreak) {
      final yesterday = today.subtract(const Duration(days: 1));
      final yesterdayKey = _dateKey(yesterday);

      if (student.streakLastDate == null) {
        newStreak = 1;
      } else {
        final lastKey = _dateKey(student.streakLastDate!);
        if (lastKey == yesterdayKey) {
          newStreak = student.streakTumbler + 1;
        } else {
          newStreak = 1;
        }
      }

      milestoneBonus = streakMilestoneBonuses[newStreak] ?? 0;
    }

    final totalXpGained = actionType.xp + milestoneBonus;
    final newTotalXp = student.totalXp + totalXpGained;
    final newLevel = StudentModel.computeLevel(newTotalXp);
    final logId = const Uuid().v4();

    await _firestore.runTransaction((tx) async {
      final studentRef =
          _firestore.collection('students').doc(student.id);

      final Map<String, dynamic> studentUpdate = {
        'total_xp': newTotalXp,
        'level': newLevel,
      };

      if (actionType.hasStreak) {
        studentUpdate['streak_tumbler'] = newStreak;
        studentUpdate['streak_last_date'] = Timestamp.fromDate(
          DateTime(today.year, today.month, today.day),
        );
      }

      tx.update(studentRef, studentUpdate);

      final logRef = _firestore.collection('action_logs').doc(logId);
      tx.set(logRef, {
        'student_id': student.id,
        'uid_nfc': uidNfc,
        'action_type': actionType.id,
        'xp_earned': actionType.xp,
        'timestamp': Timestamp.fromDate(today),
        'teacher_id': teacherId,
        'date_key': todayKey,
        'status': TapStatus.success.toFirestoreString(),
      });

      final leaderboardRef = _firestore
          .collection('leaderboard')
          .doc(student.kelas)
          .collection('entries')
          .doc(student.id);

      tx.set(leaderboardRef, {
        'nama': student.nama,
        'total_xp': newTotalXp,
        'streak_tumbler': actionType.hasStreak ? newStreak : student.streakTumbler,
        'last_updated': Timestamp.fromDate(today),
      }, SetOptions(merge: true));
    });

    final updatedStudent = student.copyWith(
      totalXp: newTotalXp,
      level: newLevel,
      streakTumbler: actionType.hasStreak ? newStreak : student.streakTumbler,
      streakLastDate: actionType.hasStreak
          ? DateTime(today.year, today.month, today.day)
          : student.streakLastDate,
    );

    return TapSuccess(
      student: updatedStudent,
      xpEarned: actionType.xp,
      newStreak: newStreak,
      milestoneBonus: milestoneBonus,
    );
  }
}
