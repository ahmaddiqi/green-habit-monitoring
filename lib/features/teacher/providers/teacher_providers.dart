import 'package:ecoquest/core/firebase/firebase_providers.dart';
import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/features/teacher/data/tap_repository.dart';
import 'package:ecoquest/features/teacher/data/tap_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tapRepositoryProvider = Provider<TapRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return TapRepository(firestore: firestore);
});

final selectedActionProvider = StateProvider<ActionType?>((ref) => null);

final tapResultProvider = StateProvider<TapResult?>((ref) => null);
