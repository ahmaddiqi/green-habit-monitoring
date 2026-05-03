import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest/features/student/data/leaderboard_repository.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  QueryDocumentSnapshot,
  QuerySnapshot,
  Query,
])
import 'leaderboard_repository_test.mocks.dart';

void main() {
  group('LeaderboardRepository', () {
    late MockFirebaseFirestore mockFirestore;
    late LeaderboardRepository repository;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      repository = LeaderboardRepository(firestore: mockFirestore);
    });

    group('getLeaderboard', () {
      test('returns entries ordered by totalXp desc', () async {
        final mockCollection =
            MockCollectionReference<Map<String, dynamic>>();
        final mockQuery = MockQuery<Map<String, dynamic>>();
        final mockQuerySnap =
            MockQuerySnapshot<Map<String, dynamic>>();

        when(mockFirestore.collection('students'))
            .thenReturn(mockCollection);
        when(mockCollection.where('kelas', isEqualTo: '8B'))
            .thenReturn(mockQuery);
        when(mockQuery.orderBy('total_xp', descending: true))
            .thenReturn(mockQuery);
        when(mockQuery.limit(20)).thenReturn(mockQuery);

        final doc1 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc1.id).thenReturn('stu_1');
        when(doc1.data()).thenReturn(<String, dynamic>{
          'nama': 'Andi Wijaya',
          'total_xp': 450,
          'streak_tumbler': 7,
          'kelas': '8B',
        });

        final doc2 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc2.id).thenReturn('stu_2');
        when(doc2.data()).thenReturn(<String, dynamic>{
          'nama': 'Budi Santoso',
          'total_xp': 320,
          'streak_tumbler': 3,
          'kelas': '8B',
        });

        final doc3 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc3.id).thenReturn('stu_3');
        when(doc3.data()).thenReturn(<String, dynamic>{
          'nama': 'Citra Dewi',
          'total_xp': 280,
          'streak_tumbler': 0,
          'kelas': '8B',
        });

        when(mockQuerySnap.docs).thenReturn([doc1, doc2, doc3]);
        when(mockQuery.snapshots())
            .thenAnswer((_) => Stream.value(mockQuerySnap));

        final stream = repository.getLeaderboard('8B');
        final entries = await stream.first;

        expect(entries.length, equals(3));
        expect(entries[0].totalXp, equals(450));
        expect(entries[1].totalXp, equals(320));
        expect(entries[2].totalXp, equals(280));
      });

      test('rank field is assigned correctly (1-indexed)', () async {
        final mockCollection =
            MockCollectionReference<Map<String, dynamic>>();
        final mockQuery = MockQuery<Map<String, dynamic>>();
        final mockQuerySnap =
            MockQuerySnapshot<Map<String, dynamic>>();

        when(mockFirestore.collection('students'))
            .thenReturn(mockCollection);
        when(mockCollection.where('kelas', isEqualTo: '8B'))
            .thenReturn(mockQuery);
        when(mockQuery.orderBy('total_xp', descending: true))
            .thenReturn(mockQuery);
        when(mockQuery.limit(20)).thenReturn(mockQuery);

        final doc1 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc1.id).thenReturn('stu_1');
        when(doc1.data()).thenReturn(<String, dynamic>{
          'nama': 'Andi Wijaya',
          'total_xp': 450,
          'streak_tumbler': 7,
          'kelas': '8B',
        });

        final doc2 = MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(doc2.id).thenReturn('stu_2');
        when(doc2.data()).thenReturn(<String, dynamic>{
          'nama': 'Budi Santoso',
          'total_xp': 320,
          'streak_tumbler': 3,
          'kelas': '8B',
        });

        when(mockQuerySnap.docs).thenReturn([doc1, doc2]);
        when(mockQuery.snapshots())
            .thenAnswer((_) => Stream.value(mockQuerySnap));

        final stream = repository.getLeaderboard('8B');
        final entries = await stream.first;

        expect(entries[0].rank, equals(1));
        expect(entries[0].nama, equals('Andi Wijaya'));
        expect(entries[1].rank, equals(2));
        expect(entries[1].nama, equals('Budi Santoso'));
      });
    });
  });
}
