import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoquest/core/firebase/firebase_providers.dart';
import 'package:ecoquest/features/shared/models/action_log_model.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';
import 'package:ecoquest/features/student/data/leaderboard_repository.dart';
import 'package:ecoquest/features/student/data/student_repository.dart';

final currentStudentIdProvider = StateProvider<String>(
  (ref) => 'student_001',
);

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepository(firestore: ref.watch(firestoreProvider));
});

final leaderboardRepositoryProvider =
    Provider<LeaderboardRepository>((ref) {
  return LeaderboardRepository(firestore: ref.watch(firestoreProvider));
});

final studentProvider = StreamProvider<StudentModel>((ref) {
  final studentId = ref.watch(currentStudentIdProvider);
  return ref.watch(studentRepositoryProvider).getStudent(studentId);
});

final actionLogsProvider =
    StreamProvider<List<ActionLogModel>>((ref) {
  final studentId = ref.watch(currentStudentIdProvider);
  return ref
      .watch(studentRepositoryProvider)
      .getActionLogs(studentId);
});

final leaderboardProvider =
    StreamProvider.family<List<LeaderboardEntry>, String>(
  (ref, kelas) {
    return ref
        .watch(leaderboardRepositoryProvider)
        .getLeaderboard(kelas);
  },
);
