import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest/features/shared/models/action_log_model.dart';
import 'package:ecoquest/features/shared/models/student_model.dart';

class StudentRepository {
  StudentRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Stream<StudentModel> getStudent(String studentId) {
    return _firestore
        .collection('students')
        .doc(studentId)
        .snapshots()
        .map((doc) => StudentModel.fromFirestore(doc));
  }

  Stream<List<ActionLogModel>> getActionLogs(String studentId) {
    return _firestore
        .collection('action_logs')
        .where('student_id', isEqualTo: studentId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ActionLogModel.fromFirestore(doc))
              .toList(),
        );
  }
}
