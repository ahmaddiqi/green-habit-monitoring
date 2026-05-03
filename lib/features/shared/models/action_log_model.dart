import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest/core/constants/action_types.dart';

enum TapStatus {
  success,
  duplicate,
  cardNotFound,
  cardDisabled;

  String toFirestoreString() {
    switch (this) {
      case TapStatus.success:
        return 'success';
      case TapStatus.duplicate:
        return 'duplicate';
      case TapStatus.cardNotFound:
        return 'card_not_found';
      case TapStatus.cardDisabled:
        return 'card_disabled';
    }
  }

  static TapStatus fromString(String value) {
    switch (value) {
      case 'success':
        return TapStatus.success;
      case 'duplicate':
        return TapStatus.duplicate;
      case 'card_not_found':
        return TapStatus.cardNotFound;
      case 'card_disabled':
        return TapStatus.cardDisabled;
      default:
        return TapStatus.success;
    }
  }
}

class ActionLogModel {
  const ActionLogModel({
    required this.id,
    required this.studentId,
    required this.uidNfc,
    required this.actionType,
    required this.xpEarned,
    required this.timestamp,
    required this.teacherId,
    required this.dateKey,
    required this.status,
  });

  final String id;
  final String studentId;
  final String uidNfc;
  final ActionType actionType;
  final int xpEarned;
  final DateTime timestamp;
  final String teacherId;
  final String dateKey;
  final TapStatus status;

  factory ActionLogModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActionLogModel.fromMap(doc.id, data);
  }

  factory ActionLogModel.fromMap(String id, Map<String, dynamic> data) {
    DateTime timestamp;
    final rawTs = data['timestamp'];
    if (rawTs is Timestamp) {
      timestamp = rawTs.toDate();
    } else if (rawTs is DateTime) {
      timestamp = rawTs;
    } else {
      timestamp = DateTime.now();
    }

    return ActionLogModel(
      id: id,
      studentId: data['student_id'] as String? ?? '',
      uidNfc: data['uid_nfc'] as String? ?? '',
      actionType: ActionType.fromId(data['action_type'] as String),
      xpEarned: (data['xp_earned'] as num?)?.toInt() ?? 0,
      timestamp: timestamp,
      teacherId: data['teacher_id'] as String? ?? '',
      dateKey: data['date_key'] as String? ?? '',
      status: TapStatus.fromString(data['status'] as String? ?? 'success'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'student_id': studentId,
      'uid_nfc': uidNfc,
      'action_type': actionType.id,
      'xp_earned': xpEarned,
      'timestamp': Timestamp.fromDate(timestamp),
      'teacher_id': teacherId,
      'date_key': dateKey,
      'status': status.toFirestoreString(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  ActionLogModel copyWith({
    String? id,
    String? studentId,
    String? uidNfc,
    ActionType? actionType,
    int? xpEarned,
    DateTime? timestamp,
    String? teacherId,
    String? dateKey,
    TapStatus? status,
  }) {
    return ActionLogModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      uidNfc: uidNfc ?? this.uidNfc,
      actionType: actionType ?? this.actionType,
      xpEarned: xpEarned ?? this.xpEarned,
      timestamp: timestamp ?? this.timestamp,
      teacherId: teacherId ?? this.teacherId,
      dateKey: dateKey ?? this.dateKey,
      status: status ?? this.status,
    );
  }
}
