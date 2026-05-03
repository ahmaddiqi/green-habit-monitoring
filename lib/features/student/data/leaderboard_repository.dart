import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.studentId,
    required this.nama,
    required this.totalXp,
    required this.streakTumbler,
    required this.rank,
  });

  final String studentId;
  final String nama;
  final int totalXp;
  final int streakTumbler;
  final int rank;

  LeaderboardEntry copyWith({
    String? studentId,
    String? nama,
    int? totalXp,
    int? streakTumbler,
    int? rank,
  }) {
    return LeaderboardEntry(
      studentId: studentId ?? this.studentId,
      nama: nama ?? this.nama,
      totalXp: totalXp ?? this.totalXp,
      streakTumbler: streakTumbler ?? this.streakTumbler,
      rank: rank ?? this.rank,
    );
  }
}

class LeaderboardRepository {
  LeaderboardRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Stream<List<LeaderboardEntry>> getLeaderboard(String kelas) {
    return _firestore
        .collection('students')
        .where('kelas', isEqualTo: kelas)
        .orderBy('total_xp', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) {
      return snap.docs.asMap().entries.map((entry) {
        final index = entry.key;
        final doc = entry.value;
        final data = doc.data();
        return LeaderboardEntry(
          studentId: doc.id,
          nama: data['nama'] as String? ?? '',
          totalXp: (data['total_xp'] as num?)?.toInt() ?? 0,
          streakTumbler: (data['streak_tumbler'] as num?)?.toInt() ?? 0,
          rank: index + 1,
        );
      }).toList();
    });
  }
}
