import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest/features/student/data/student_repository.dart';
import 'package:ecoquest/core/constants/action_types.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  DocumentReference,
  DocumentSnapshot,
  QueryDocumentSnapshot,
  QuerySnapshot,
  Query,
])
import 'student_repository_test.mocks.dart';

void main() {
  group('StudentRepository', () {
    late MockFirebaseFirestore mockFirestore;
    late StudentRepository repository;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      repository = StudentRepository(firestore: mockFirestore);
    });

    group('getStudent', () {
      test('returns StudentModel matching Firestore doc', () async {
        final mockCollection =
            MockCollectionReference<Map<String, dynamic>>();
        final mockDoc =
            MockDocumentReference<Map<String, dynamic>>();
        final mockSnapshot =
            MockDocumentSnapshot<Map<String, dynamic>>();

        when(mockFirestore.collection('students'))
            .thenReturn(mockCollection);
        when(mockCollection.doc('student_001')).thenReturn(mockDoc);

        final testData = <String, dynamic>{
          'uid_nfc': 'nfc-001',
          'nama': 'Budi Santoso',
          'kelas': '8B',
          'role': 'student',
          'total_xp': 250,
          'level': 3,
          'streak_tumbler': 5,
          'streak_last_date': null,
          'photo_url': null,
          'is_active': true,
        };

        when(mockSnapshot.exists).thenReturn(true);
        when(mockSnapshot.id).thenReturn('student_001');
        when(mockSnapshot.data()).thenReturn(testData);
        when(mockDoc.snapshots())
            .thenAnswer((_) => Stream.value(mockSnapshot));

        final stream = repository.getStudent('student_001');
        final student = await stream.first;

        expect(student.id, equals('student_001'));
        expect(student.nama, equals('Budi Santoso'));
        expect(student.totalXp, equals(250));
        expect(student.level, equals(3));
        expect(student.kelas, equals('8B'));
      });
    });

    group('getActionLogs', () {
      test('returns list ordered by timestamp desc', () async {
        final mockCollection =
            MockCollectionReference<Map<String, dynamic>>();
        final mockQuery =
            MockQuery<Map<String, dynamic>>();
        final mockQuerySnap =
            MockQuerySnapshot<Map<String, dynamic>>();

        when(mockFirestore.collection('action_logs'))
            .thenReturn(mockCollection);
        when(mockCollection.where('student_id',
                isEqualTo: 'student_001'))
            .thenReturn(mockQuery);
        when(mockQuery.orderBy('timestamp', descending: true))
            .thenReturn(mockQuery);

        final now = DateTime.now();
        final earlier = now.subtract(const Duration(hours: 1));

        final doc1 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc1.id).thenReturn('log_1');
        when(doc1.data()).thenReturn(<String, dynamic>{
          'student_id': 'student_001',
          'uid_nfc': 'nfc-001',
          'action_type': 'bawa_tumbler',
          'xp_earned': 10,
          'timestamp': Timestamp.fromDate(now),
          'teacher_id': 'teacher_001',
          'date_key': '2026-05-03',
          'status': 'success',
        });

        final doc2 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc2.id).thenReturn('log_2');
        when(doc2.data()).thenReturn(<String, dynamic>{
          'student_id': 'student_001',
          'uid_nfc': 'nfc-001',
          'action_type': 'sampah_organik',
          'xp_earned': 5,
          'timestamp': Timestamp.fromDate(earlier),
          'teacher_id': 'teacher_001',
          'date_key': '2026-05-02',
          'status': 'success',
        });

        when(mockQuerySnap.docs).thenReturn([doc1, doc2]);
        when(mockQuery.snapshots())
            .thenAnswer((_) => Stream.value(mockQuerySnap));

        final stream = repository.getActionLogs('student_001');
        final logs = await stream.first;

        expect(logs.length, equals(2));
        expect(logs[0].id, equals('log_1'));
        expect(logs[0].actionType, equals(ActionType.bawaTumbler));
        expect(logs[1].id, equals('log_2'));
        expect(logs[1].actionType, equals(ActionType.sampahOrganik));
      });
    });
  });
}
