import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel {
  const StudentModel({
    required this.id,
    required this.uidNfc,
    required this.nama,
    required this.kelas,
    required this.role,
    required this.totalXp,
    required this.level,
    required this.streakTumbler,
    required this.streakLastDate,
    required this.photoUrl,
    required this.isActive,
  });

  final String id;
  final String uidNfc;
  final String nama;
  final String kelas;
  final String role;
  final int totalXp;
  final int level;
  final int streakTumbler;
  final DateTime? streakLastDate;
  final String? photoUrl;
  final bool isActive;

  static int computeLevel(int xp) => (xp ~/ 100) + 1;

  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudentModel.fromMap(doc.id, data);
  }

  factory StudentModel.fromMap(String id, Map<String, dynamic> data) {
    DateTime? streakLastDate;
    final rawDate = data['streak_last_date'];
    if (rawDate is Timestamp) {
      streakLastDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      streakLastDate = rawDate;
    }

    return StudentModel(
      id: id,
      uidNfc: data['uid_nfc'] as String? ?? '',
      nama: data['nama'] as String? ?? '',
      kelas: data['kelas'] as String? ?? '',
      role: data['role'] as String? ?? 'student',
      totalXp: (data['total_xp'] as num?)?.toInt() ?? 0,
      level: (data['level'] as num?)?.toInt() ?? 1,
      streakTumbler: (data['streak_tumbler'] as num?)?.toInt() ?? 0,
      streakLastDate: streakLastDate,
      photoUrl: data['photo_url'] as String?,
      isActive: data['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid_nfc': uidNfc,
      'nama': nama,
      'kelas': kelas,
      'role': role,
      'total_xp': totalXp,
      'level': level,
      'streak_tumbler': streakTumbler,
      'streak_last_date':
          streakLastDate != null ? Timestamp.fromDate(streakLastDate!) : null,
      'photo_url': photoUrl,
      'is_active': isActive,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  StudentModel copyWith({
    String? id,
    String? uidNfc,
    String? nama,
    String? kelas,
    String? role,
    int? totalXp,
    int? level,
    int? streakTumbler,
    DateTime? streakLastDate,
    String? photoUrl,
    bool? isActive,
  }) {
    return StudentModel(
      id: id ?? this.id,
      uidNfc: uidNfc ?? this.uidNfc,
      nama: nama ?? this.nama,
      kelas: kelas ?? this.kelas,
      role: role ?? this.role,
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      streakTumbler: streakTumbler ?? this.streakTumbler,
      streakLastDate: streakLastDate ?? this.streakLastDate,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
